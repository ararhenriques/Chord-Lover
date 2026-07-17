#include "android_audio_driver.hpp"

#ifdef __ANDROID__

#include <algorithm>

namespace chord_lover::godot_adapter {

AndroidAudioDriver::AndroidAudioDriver(std::shared_ptr<SynthEngine> engine) noexcept
    : engine_(std::move(engine)) {
}

AndroidAudioDriver::~AndroidAudioDriver() {
    stop();
}

bool AndroidAudioDriver::start() noexcept {
    if (is_running()) {
        return true;
    }
    stop();
    if (!open(oboe::SharingMode::Exclusive)) {
        stop();
        if (!open(oboe::SharingMode::Shared)) {
            stop();
            return false;
        }
    }

    sample_rate_ = stream_->getSampleRate();
    frames_per_burst_ = stream_->getFramesPerBurst();
    const int requested_buffer = std::max(
        frames_per_burst_ * preferred_buffer_burst_count_, 1);
    const auto buffer_result = stream_->setBufferSizeInFrames(requested_buffer);
    buffer_size_frames_ = buffer_result ? buffer_result.value() : stream_->getBufferSizeInFrames();
    engine_->set_sample_rate(static_cast<double>(sample_rate_));

    if (stream_->requestStart() != oboe::Result::OK) {
        stop();
        return false;
    }
    return true;
}

void AndroidAudioDriver::stop() noexcept {
    if (!stream_) {
        return;
    }
    (void)stream_->requestStop();
    (void)stream_->close();
    stream_.reset();
    sample_rate_ = 0;
    frames_per_burst_ = 0;
    buffer_size_frames_ = 0;
}

bool AndroidAudioDriver::is_running() const noexcept {
    if (!stream_) {
        return false;
    }
    const auto state = stream_->getState();
    return state == oboe::StreamState::Started || state == oboe::StreamState::Starting;
}

bool AndroidAudioDriver::set_buffer_burst_count(int burst_count) noexcept {
    const int requested_bursts = std::clamp(burst_count, 2, 6);
    if (!stream_ || frames_per_burst_ <= 0) {
        preferred_buffer_burst_count_ = requested_bursts;
        return true;
    }

    const auto result = stream_->setBufferSizeInFrames(frames_per_burst_ * requested_bursts);
    if (!result) {
        return false;
    }
    preferred_buffer_burst_count_ = requested_bursts;
    buffer_size_frames_ = result.value();
    return true;
}

int AndroidAudioDriver::preferred_buffer_burst_count() const noexcept {
    return preferred_buffer_burst_count_;
}

int AndroidAudioDriver::sample_rate() const noexcept {
    return sample_rate_;
}

int AndroidAudioDriver::frames_per_burst() const noexcept {
    return frames_per_burst_;
}

int AndroidAudioDriver::buffer_size_frames() const noexcept {
    return buffer_size_frames_;
}

int AndroidAudioDriver::xrun_count() const noexcept {
    if (!stream_) {
        return 0;
    }
    const auto result = stream_->getXRunCount();
    return result ? result.value() : 0;
}

oboe::DataCallbackResult AndroidAudioDriver::onAudioReady(
    oboe::AudioStream* stream,
    void* audio_data,
    int32_t frame_count) {
    (void)stream;
    if (!engine_ || audio_data == nullptr || frame_count <= 0) {
        return oboe::DataCallbackResult::Stop;
    }
    engine_->render(static_cast<float*>(audio_data), static_cast<std::size_t>(frame_count));
    return oboe::DataCallbackResult::Continue;
}

bool AndroidAudioDriver::open(oboe::SharingMode sharing_mode) noexcept {
    oboe::AudioStreamBuilder builder;
    builder.setDirection(oboe::Direction::Output);
    builder.setPerformanceMode(oboe::PerformanceMode::LowLatency);
    builder.setSharingMode(sharing_mode);
    builder.setFormat(oboe::AudioFormat::Float);
    builder.setFormatConversionAllowed(true);
    builder.setChannelCount(2);
    builder.setChannelConversionAllowed(true);
    builder.setUsage(oboe::Usage::Game);
    builder.setContentType(oboe::ContentType::Music);
    builder.setDataCallback(this);
    return builder.openStream(stream_) == oboe::Result::OK && stream_ != nullptr;
}

} // namespace chord_lover::godot_adapter

#endif
