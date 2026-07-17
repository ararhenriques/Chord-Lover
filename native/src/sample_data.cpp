#include "chord_lover/sample_data.hpp"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <limits>

namespace chord_lover {
namespace {

std::uint16_t u16(const unsigned char* p) noexcept {
    return static_cast<std::uint16_t>(p[0]) |
        (static_cast<std::uint16_t>(p[1]) << 8u);
}

std::uint32_t u32(const unsigned char* p) noexcept {
    return static_cast<std::uint32_t>(p[0]) |
        (static_cast<std::uint32_t>(p[1]) << 8u) |
        (static_cast<std::uint32_t>(p[2]) << 16u) |
        (static_cast<std::uint32_t>(p[3]) << 24u);
}

float decode_sample(const unsigned char* p, std::uint16_t format, std::uint16_t bits) noexcept {
    if (format == 3 && bits == 32) {
        float value = 0.0f;
        std::memcpy(&value, p, sizeof(value));
        return std::isfinite(value) ? std::clamp(value, -1.0f, 1.0f) : 0.0f;
    }
    if (format != 1) {
        return 0.0f;
    }
    switch (bits) {
    case 8:
        return (static_cast<float>(*p) - 128.0f) / 128.0f;
    case 16: {
        const auto value = static_cast<std::int16_t>(u16(p));
        return static_cast<float>(value) / 32768.0f;
    }
    case 24: {
        std::int32_t value = static_cast<std::int32_t>(p[0]) |
            (static_cast<std::int32_t>(p[1]) << 8) |
            (static_cast<std::int32_t>(p[2]) << 16);
        if ((value & 0x00800000) != 0) {
            value |= static_cast<std::int32_t>(0xFF000000);
        }
        return static_cast<float>(value) / 8388608.0f;
    }
    case 32: {
        const auto value = static_cast<std::int32_t>(u32(p));
        return static_cast<float>(value) / 2147483648.0f;
    }
    default:
        return 0.0f;
    }
}

} // namespace

SampleLoadResult load_wav_sample(const std::string& path, float maximum_seconds) {
    std::ifstream file(path, std::ios::binary);
    if (!file) {
        return {nullptr, "Could not open the WAV file."};
    }
    std::vector<unsigned char> bytes(
        (std::istreambuf_iterator<char>(file)), std::istreambuf_iterator<char>());
    if (bytes.size() < 44 || std::memcmp(bytes.data(), "RIFF", 4) != 0 ||
        std::memcmp(bytes.data() + 8, "WAVE", 4) != 0) {
        return {nullptr, "The selected file is not a valid RIFF/WAVE file."};
    }

    std::uint16_t format = 0;
    std::uint16_t channels = 0;
    std::uint32_t sample_rate = 0;
    std::uint16_t block_align = 0;
    std::uint16_t bits = 0;
    const unsigned char* audio = nullptr;
    std::size_t audio_bytes = 0;
    for (std::size_t offset = 12; offset + 8 <= bytes.size();) {
        const auto chunk_size = static_cast<std::size_t>(u32(bytes.data() + offset + 4));
        const auto data_offset = offset + 8;
        if (data_offset + chunk_size > bytes.size()) {
            return {nullptr, "The WAV file contains a damaged chunk."};
        }
        if (std::memcmp(bytes.data() + offset, "fmt ", 4) == 0 && chunk_size >= 16) {
            format = u16(bytes.data() + data_offset);
            channels = u16(bytes.data() + data_offset + 2);
            sample_rate = u32(bytes.data() + data_offset + 4);
            block_align = u16(bytes.data() + data_offset + 12);
            bits = u16(bytes.data() + data_offset + 14);
        } else if (std::memcmp(bytes.data() + offset, "data", 4) == 0) {
            audio = bytes.data() + data_offset;
            audio_bytes = chunk_size;
        }
        offset = data_offset + chunk_size + (chunk_size & 1u);
    }

    const bool supported_bits = bits == 8 || bits == 16 || bits == 24 || bits == 32;
    if (audio == nullptr || channels == 0 || channels > 8 || sample_rate < 8000 ||
        sample_rate > 192000 || block_align == 0 || !supported_bits || (format != 1 && format != 3) ||
        (format == 3 && bits != 32)) {
        return {nullptr, "Use an 8/16/24/32-bit PCM or 32-bit float WAV file."};
    }

    const auto available_frames = audio_bytes / block_align;
    const auto frame_limit = static_cast<std::size_t>(
        std::max(1.0f, maximum_seconds) * static_cast<float>(sample_rate));
    const auto frames = std::min(available_frames, frame_limit);
    if (frames == 0) {
        return {nullptr, "The WAV file contains no audio."};
    }
    const auto bytes_per_sample = static_cast<std::size_t>(bits / 8u);
    auto decoded = std::make_shared<SampleData>();
    decoded->sample_rate = sample_rate;
    decoded->display_name = std::filesystem::path(path).stem().string();
    decoded->mono_samples.resize(frames);
    for (std::size_t frame = 0; frame < frames; ++frame) {
        float sum = 0.0f;
        const auto* frame_data = audio + (frame * block_align);
        for (std::uint16_t channel = 0; channel < channels; ++channel) {
            sum += decode_sample(frame_data + (channel * bytes_per_sample), format, bits);
        }
        decoded->mono_samples[frame] = std::clamp(sum / static_cast<float>(channels), -1.0f, 1.0f);
    }
    return {decoded, {}};
}

} // namespace chord_lover
