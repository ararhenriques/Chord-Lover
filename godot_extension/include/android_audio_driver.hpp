#pragma once

#ifdef __ANDROID__

#include "chord_lover/synth_engine.hpp"

#include <oboe/Oboe.h>

#include <cstdint>
#include <memory>

namespace chord_lover::godot_adapter {

class AndroidAudioDriver final : public oboe::AudioStreamDataCallback {
public:
    explicit AndroidAudioDriver(std::shared_ptr<SynthEngine> engine) noexcept;
    ~AndroidAudioDriver();

    AndroidAudioDriver(const AndroidAudioDriver&) = delete;
    AndroidAudioDriver& operator=(const AndroidAudioDriver&) = delete;

    [[nodiscard]] bool start() noexcept;
    void stop() noexcept;
    [[nodiscard]] bool is_running() const noexcept;
    [[nodiscard]] bool set_buffer_burst_count(int burst_count) noexcept;
    [[nodiscard]] int preferred_buffer_burst_count() const noexcept;
    [[nodiscard]] int sample_rate() const noexcept;
    [[nodiscard]] int frames_per_burst() const noexcept;
    [[nodiscard]] int buffer_size_frames() const noexcept;
    [[nodiscard]] int xrun_count() const noexcept;

    oboe::DataCallbackResult onAudioReady(
        oboe::AudioStream* stream,
        void* audio_data,
        int32_t frame_count) override;

private:
    [[nodiscard]] bool open(oboe::SharingMode sharing_mode) noexcept;

    std::shared_ptr<SynthEngine> engine_;
    std::shared_ptr<oboe::AudioStream> stream_;
    int sample_rate_ = 0;
    int preferred_buffer_burst_count_ = 3;
    int frames_per_burst_ = 0;
    int buffer_size_frames_ = 0;
};

} // namespace chord_lover::godot_adapter

#endif
