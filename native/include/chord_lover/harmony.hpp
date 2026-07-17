#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>

namespace chord_lover {

enum class ScaleFamily : std::uint8_t {
    Major,
    NaturalMinor,
};

enum class TriadQuality : std::uint8_t {
    Major,
    Minor,
    Diminished,
};

enum class ChordColor : std::uint8_t {
    Base,
    MajorMinor,
    Dominant7,
    MajorMinor7,
    Ninth,
    Sus4,
    SixthSus2,
    Diminished,
    Augmented,
    ExtendedMajorMinor,
    ExtendedDominant9,
    ExtendedAdd11,
    ExtendedMinor11,
    ExtendedDominant7Sharp9,
    ExtendedAdd9,
    ExtendedSus4Seven,
    ExtendedHalfDiminished7,
    ChromaticMinorMajor7,
    ChromaticDominant13,
    ChromaticSixNine,
    ChromaticDominant7Altered,
    ChromaticMajor13,
    ChromaticDominant7Flat9,
    ChromaticHalfDiminished7,
    ChromaticMajor7Sharp11,
};

enum class ChordType : std::uint8_t {
    Major,
    Minor,
    Diminished,
    Augmented,
    Dominant7,
    Major7,
    Minor7,
    Major6,
    Sus2,
    Sus4,
    MajorAdd9,
    MinorAdd9,
    MajorAdd11,
    MinorAdd11,
    Dominant9,
    Minor11,
    Dominant7Sharp9,
    Sus4Seven,
    HalfDiminished7,
    MinorMajor7,
    Major13,
    SixNine,
    Major7Sharp11,
    Dominant13,
    Dominant7Flat9,
    Dominant7Altered,
};

struct Chord {
    // Harmonic chord definitions use at most five unique tones. Strum mode
    // can expand them across octaves into as many as twelve virtual strings.
    static constexpr std::size_t max_notes = 12;

    std::array<std::uint8_t, max_notes> midi_notes{};
    std::size_t note_count = 0;
    std::uint8_t degree = 1;
    std::uint8_t root_pitch_class = 0;
    ChordType type = ChordType::Major;
    std::string name;
};

class Harmony {
public:
    void set_tonic_pitch_class(std::uint8_t pitch_class) noexcept;
    void set_scale_family(ScaleFamily family) noexcept;
    void set_octave(int octave) noexcept;

    [[nodiscard]] std::uint8_t tonic_pitch_class() const noexcept;
    [[nodiscard]] ScaleFamily scale_family() const noexcept;
    [[nodiscard]] int octave() const noexcept;

    [[nodiscard]] Chord chord_for_degree(
        std::uint8_t degree,
        ChordColor color = ChordColor::Base,
        std::int8_t inversion = 0) const;

    // Returns a deterministic voicing referenced to the tonic root position.
    // The same degree and color therefore always produce the same MIDI notes.
    [[nodiscard]] Chord stable_voicing_for_degree(
        std::uint8_t degree,
        ChordColor color = ChordColor::Base,
        std::int8_t inversion = 0) const;

    // Chooses an inversion and octave placement that minimizes movement from
    // the previous chord while preserving the target chord's pitch classes.
    [[nodiscard]] static Chord smoothest_voicing(const Chord& target, const Chord& previous);

    [[nodiscard]] static const char* pitch_class_name(std::uint8_t pitch_class) noexcept;
    [[nodiscard]] static const char* chord_type_suffix(ChordType type) noexcept;

private:
    std::uint8_t tonic_pitch_class_ = 0;
    ScaleFamily scale_family_ = ScaleFamily::Major;
    int octave_ = 4;
};

} // namespace chord_lover
