#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

namespace chord_lover {

struct SampleData {
    std::vector<float> mono_samples;
    std::uint32_t sample_rate = 48000;
    std::string display_name;

    [[nodiscard]] std::size_t frame_count() const noexcept { return mono_samples.size(); }
    [[nodiscard]] float duration_seconds() const noexcept {
        return sample_rate == 0 ? 0.0f : static_cast<float>(mono_samples.size()) / static_cast<float>(sample_rate);
    }
};

struct SampleLoadResult {
    std::shared_ptr<const SampleData> sample;
    std::string error;
};

// Loads PCM/IEEE-float WAV files and folds stereo/multichannel material to
// mono. Short one-shots are deliberately held in memory so the audio callback
// never performs file I/O.
[[nodiscard]] SampleLoadResult load_wav_sample(
    const std::string& path,
    float maximum_seconds = 30.0f);

} // namespace chord_lover
