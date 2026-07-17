#pragma once

#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <fstream>
#include <string>
#include <thread>

namespace chord_lover {

// A real-time-safe stereo recorder. The audio callback only converts samples
// into a fixed SPSC ring; a background thread performs every file operation.
class WavRecorder {
public:
    static constexpr std::size_t ring_capacity_frames = 262144;

    WavRecorder() = default;
    ~WavRecorder();

    WavRecorder(const WavRecorder&) = delete;
    WavRecorder& operator=(const WavRecorder&) = delete;

    [[nodiscard]] bool start(const std::string& path, std::uint32_t sample_rate);
    [[nodiscard]] bool stop() noexcept;
    void push_interleaved(const float* samples, std::size_t frame_count) noexcept;

    [[nodiscard]] bool is_recording() const noexcept;
    [[nodiscard]] std::uint64_t captured_frame_count() const noexcept;
    [[nodiscard]] std::uint64_t dropped_frame_count() const noexcept;

private:
    void writer_loop() noexcept;
    void drain_available() noexcept;
    void write_header(std::uint32_t data_bytes) noexcept;

    std::array<std::int16_t, ring_capacity_frames * 2> ring_{};
    std::atomic<std::size_t> write_index_{0};
    std::atomic<std::size_t> read_index_{0};
    std::atomic<bool> recording_{false};
    std::atomic<bool> writer_should_stop_{false};
    std::atomic<unsigned int> active_pushes_{0};
    std::atomic<std::uint64_t> captured_frames_{0};
    std::atomic<std::uint64_t> dropped_frames_{0};

    std::ofstream file_;
    std::thread writer_thread_;
    std::uint32_t sample_rate_ = 48000;
    std::uint64_t written_frames_ = 0;
};

} // namespace chord_lover
