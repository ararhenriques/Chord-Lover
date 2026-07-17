#include "chord_lover/synth_engine.hpp"

#include <algorithm>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>

namespace {

template <typename T>
void write_little_endian(std::ofstream& stream, T value) {
    stream.write(reinterpret_cast<const char*>(&value), sizeof(T));
}

bool write_wav(const std::string& path, const std::vector<float>& samples, std::uint32_t sample_rate) {
    std::ofstream stream(path, std::ios::binary);
    if (!stream) {
        return false;
    }

    const std::uint16_t channels = 2;
    const std::uint16_t bits_per_sample = 16;
    const std::uint32_t data_bytes = static_cast<std::uint32_t>(samples.size() * sizeof(std::int16_t));
    const std::uint32_t riff_size = 36 + data_bytes;
    const std::uint32_t byte_rate = sample_rate * channels * bits_per_sample / 8;
    const std::uint16_t block_align = channels * bits_per_sample / 8;

    stream.write("RIFF", 4);
    write_little_endian(stream, riff_size);
    stream.write("WAVEfmt ", 8);
    write_little_endian(stream, std::uint32_t{16});
    write_little_endian(stream, std::uint16_t{1});
    write_little_endian(stream, channels);
    write_little_endian(stream, sample_rate);
    write_little_endian(stream, byte_rate);
    write_little_endian(stream, block_align);
    write_little_endian(stream, bits_per_sample);
    stream.write("data", 4);
    write_little_endian(stream, data_bytes);

    for (float sample : samples) {
        const auto pcm = static_cast<std::int16_t>(std::clamp(sample, -1.0f, 1.0f) * 32767.0f);
        write_little_endian(stream, pcm);
    }
    return static_cast<bool>(stream);
}

} // namespace

int main(int argc, char** argv) {
    const std::string output_path = argc > 1 ? argv[1] : "chord-lover-demo.wav";
    constexpr std::uint32_t sample_rate = 48000;
    constexpr std::size_t chord_frames = sample_rate;
    constexpr std::size_t release_frames = sample_rate / 4;
    constexpr std::array<std::uint8_t, 4> progression{1, 5, 6, 4};

    chord_lover::SynthEngine synth(sample_rate);
    synth.set_waveform(chord_lover::Waveform::Saw);
    synth.set_master_gain(0.16f);

    std::vector<float> audio;
    audio.reserve((chord_frames + release_frames) * progression.size() * 2);
    std::vector<float> block(std::max(chord_frames, release_frames) * 2);

    for (const auto degree : progression) {
        if (!synth.chord_on(degree)) {
            std::cerr << "Unable to start chord degree " << static_cast<int>(degree) << '\n';
            return 1;
        }
        synth.render(block.data(), chord_frames);
        audio.insert(audio.end(), block.begin(), block.begin() + (chord_frames * 2));

        if (!synth.chord_off(degree)) {
            std::cerr << "Unable to release chord degree " << static_cast<int>(degree) << '\n';
            return 1;
        }
        synth.render(block.data(), release_frames);
        audio.insert(audio.end(), block.begin(), block.begin() + (release_frames * 2));
    }

    if (!write_wav(output_path, audio, sample_rate)) {
        std::cerr << "Unable to write " << output_path << '\n';
        return 1;
    }

    std::cout << "Rendered C major 1-5-6-4 progression to " << output_path << '\n';
    return 0;
}

