#include "chord_lover/wav_recorder.hpp"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <limits>

namespace chord_lover {
namespace {

template <typename Value>
void write_value(std::ofstream& file, Value value) {
    file.write(reinterpret_cast<const char*>(&value), sizeof(Value));
}

} // namespace

WavRecorder::~WavRecorder() {
    (void)stop();
}

bool WavRecorder::start(const std::string& path, std::uint32_t sample_rate) {
    (void)stop();
    file_.open(path, std::ios::binary | std::ios::trunc);
    if (!file_.is_open()) {
        return false;
    }

    sample_rate_ = std::clamp<std::uint32_t>(sample_rate, 8000, 192000);
    written_frames_ = 0;
    write_index_.store(0, std::memory_order_relaxed);
    read_index_.store(0, std::memory_order_relaxed);
    captured_frames_.store(0, std::memory_order_relaxed);
    dropped_frames_.store(0, std::memory_order_relaxed);
    writer_should_stop_.store(false, std::memory_order_relaxed);
    write_header(0);

    try {
        writer_thread_ = std::thread(&WavRecorder::writer_loop, this);
    } catch (...) {
        file_.close();
        return false;
    }
    recording_.store(true, std::memory_order_release);
    return true;
}

bool WavRecorder::stop() noexcept {
    const bool was_open = file_.is_open();
    recording_.store(false, std::memory_order_release);
    while (active_pushes_.load(std::memory_order_acquire) != 0) {
        std::this_thread::yield();
    }
    writer_should_stop_.store(true, std::memory_order_release);
    if (writer_thread_.joinable()) {
        writer_thread_.join();
    }
    if (!file_.is_open()) {
        return was_open;
    }

    const auto maximum_frames = static_cast<std::uint64_t>(std::numeric_limits<std::uint32_t>::max() / 4U);
    const auto safe_frames = std::min(written_frames_, maximum_frames);
    write_header(static_cast<std::uint32_t>(safe_frames * 4U));
    file_.flush();
    const bool succeeded = file_.good();
    file_.close();
    return succeeded;
}

void WavRecorder::push_interleaved(const float* samples, std::size_t frame_count) noexcept {
    if (samples == nullptr || frame_count == 0 || !recording_.load(std::memory_order_acquire)) {
        return;
    }

    active_pushes_.fetch_add(1, std::memory_order_acq_rel);
    if (!recording_.load(std::memory_order_acquire)) {
        active_pushes_.fetch_sub(1, std::memory_order_release);
        return;
    }

    auto write = write_index_.load(std::memory_order_relaxed);
    const auto read = read_index_.load(std::memory_order_acquire);
    std::size_t accepted = 0;
    for (; accepted < frame_count; ++accepted) {
        const auto next = (write + 1) % ring_capacity_frames;
        if (next == read) {
            break;
        }
        const float left = std::clamp(samples[accepted * 2], -1.0f, 1.0f);
        const float right = std::clamp(samples[(accepted * 2) + 1], -1.0f, 1.0f);
        ring_[write * 2] = static_cast<std::int16_t>(std::lrint(left * 32767.0f));
        ring_[(write * 2) + 1] = static_cast<std::int16_t>(std::lrint(right * 32767.0f));
        write = next;
    }
    write_index_.store(write, std::memory_order_release);
    captured_frames_.fetch_add(accepted, std::memory_order_relaxed);
    dropped_frames_.fetch_add(frame_count - accepted, std::memory_order_relaxed);
    active_pushes_.fetch_sub(1, std::memory_order_release);
}

bool WavRecorder::is_recording() const noexcept {
    return recording_.load(std::memory_order_acquire);
}

std::uint64_t WavRecorder::captured_frame_count() const noexcept {
    return captured_frames_.load(std::memory_order_relaxed);
}

std::uint64_t WavRecorder::dropped_frame_count() const noexcept {
    return dropped_frames_.load(std::memory_order_relaxed);
}

void WavRecorder::writer_loop() noexcept {
    for (;;) {
        drain_available();
        const bool empty = read_index_.load(std::memory_order_relaxed) ==
            write_index_.load(std::memory_order_acquire);
        if (writer_should_stop_.load(std::memory_order_acquire) && empty) {
            break;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(3));
    }
}

void WavRecorder::drain_available() noexcept {
    auto read = read_index_.load(std::memory_order_relaxed);
    const auto write = write_index_.load(std::memory_order_acquire);
    if (read == write || !file_.is_open()) {
        return;
    }

    const std::size_t frame_count = write > read ? write - read : ring_capacity_frames - read;
    file_.write(
        reinterpret_cast<const char*>(&ring_[read * 2]),
        static_cast<std::streamsize>(frame_count * 2 * sizeof(std::int16_t)));
    read = (read + frame_count) % ring_capacity_frames;
    written_frames_ += frame_count;
    read_index_.store(read, std::memory_order_release);
}

void WavRecorder::write_header(std::uint32_t data_bytes) noexcept {
    if (!file_.is_open()) {
        return;
    }
    file_.seekp(0, std::ios::beg);
    file_.write("RIFF", 4);
    write_value(file_, static_cast<std::uint32_t>(36U + data_bytes));
    file_.write("WAVE", 4);
    file_.write("fmt ", 4);
    write_value(file_, static_cast<std::uint32_t>(16));
    write_value(file_, static_cast<std::uint16_t>(1));
    write_value(file_, static_cast<std::uint16_t>(2));
    write_value(file_, sample_rate_);
    write_value(file_, static_cast<std::uint32_t>(sample_rate_ * 4U));
    write_value(file_, static_cast<std::uint16_t>(4));
    write_value(file_, static_cast<std::uint16_t>(16));
    file_.write("data", 4);
    write_value(file_, data_bytes);
    file_.seekp(0, std::ios::end);
}

} // namespace chord_lover
