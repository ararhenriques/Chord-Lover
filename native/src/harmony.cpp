#include "chord_lover/harmony.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <limits>
#include <stdexcept>

namespace chord_lover {
namespace {

constexpr std::array<int, 7> major_intervals{0, 2, 4, 5, 7, 9, 11};
constexpr std::array<TriadQuality, 7> major_qualities{
    TriadQuality::Major,
    TriadQuality::Minor,
    TriadQuality::Minor,
    TriadQuality::Major,
    TriadQuality::Major,
    TriadQuality::Minor,
    TriadQuality::Diminished,
};

constexpr std::array<int, 7> natural_minor_intervals{0, 2, 3, 5, 7, 8, 10};
constexpr std::array<TriadQuality, 7> natural_minor_qualities{
    TriadQuality::Minor,
    TriadQuality::Diminished,
    TriadQuality::Major,
    TriadQuality::Minor,
    TriadQuality::Minor,
    TriadQuality::Major,
    TriadQuality::Major,
};

struct Formula {
    std::array<int, Chord::max_notes> intervals{};
    std::size_t count = 0;
};

ChordType resolve_type(TriadQuality base, ChordColor color) {
    const bool minor_family = base != TriadQuality::Major;

    switch (color) {
    case ChordColor::Base:
        if (base == TriadQuality::Major) {
            return ChordType::Major;
        }
        if (base == TriadQuality::Minor) {
            return ChordType::Minor;
        }
        return ChordType::Diminished;
    case ChordColor::MajorMinor:
        return minor_family ? ChordType::Major : ChordType::Minor;
    case ChordColor::Dominant7:
        return ChordType::Dominant7;
    case ChordColor::MajorMinor7:
        return minor_family ? ChordType::Minor7 : ChordType::Major7;
    case ChordColor::Ninth:
        return minor_family ? ChordType::MinorAdd9 : ChordType::MajorAdd9;
    case ChordColor::Sus4:
        return ChordType::Sus4;
    case ChordColor::SixthSus2:
        return minor_family ? ChordType::Sus2 : ChordType::Major6;
    case ChordColor::Diminished:
        return ChordType::Diminished;
    case ChordColor::Augmented:
        return ChordType::Augmented;
    case ChordColor::ExtendedMajorMinor:
        return minor_family ? ChordType::Major : ChordType::Minor;
    case ChordColor::ExtendedDominant9:
        return ChordType::Dominant9;
    case ChordColor::ExtendedAdd11:
        return minor_family ? ChordType::MinorAdd11 : ChordType::MajorAdd11;
    case ChordColor::ExtendedMinor11:
        return ChordType::Minor11;
    case ChordColor::ExtendedDominant7Sharp9:
        return ChordType::Dominant7Sharp9;
    case ChordColor::ExtendedAdd9:
        return minor_family ? ChordType::MinorAdd9 : ChordType::MajorAdd9;
    case ChordColor::ExtendedSus4Seven:
        return ChordType::Sus4Seven;
    case ChordColor::ExtendedHalfDiminished7:
    case ChordColor::ChromaticHalfDiminished7:
        return ChordType::HalfDiminished7;
    case ChordColor::ChromaticMinorMajor7:
        return ChordType::MinorMajor7;
    case ChordColor::ChromaticDominant13:
        return ChordType::Dominant13;
    case ChordColor::ChromaticSixNine:
        return ChordType::SixNine;
    case ChordColor::ChromaticDominant7Altered:
        return ChordType::Dominant7Altered;
    case ChordColor::ChromaticMajor13:
        return ChordType::Major13;
    case ChordColor::ChromaticDominant7Flat9:
        return ChordType::Dominant7Flat9;
    case ChordColor::ChromaticMajor7Sharp11:
        return ChordType::Major7Sharp11;
    }

    return ChordType::Major;
}

Formula formula_for(ChordType type) {
    switch (type) {
    case ChordType::Major:
        return {{{0, 4, 7, 0, 0}}, 3};
    case ChordType::Minor:
        return {{{0, 3, 7, 0, 0}}, 3};
    case ChordType::Diminished:
        return {{{0, 3, 6, 0, 0}}, 3};
    case ChordType::Augmented:
        return {{{0, 4, 8, 0, 0}}, 3};
    case ChordType::Dominant7:
        return {{{0, 4, 7, 10, 0}}, 4};
    case ChordType::Major7:
        return {{{0, 4, 7, 11, 0}}, 4};
    case ChordType::Minor7:
        return {{{0, 3, 7, 10, 0}}, 4};
    case ChordType::Major6:
        return {{{0, 4, 7, 9, 0}}, 4};
    case ChordType::Sus2:
        return {{{0, 2, 7, 0, 0}}, 3};
    case ChordType::Sus4:
        return {{{0, 5, 7, 0, 0}}, 3};
    case ChordType::MajorAdd9:
        return {{{0, 4, 7, 14, 0}}, 4};
    case ChordType::MinorAdd9:
        return {{{0, 3, 7, 14, 0}}, 4};
    case ChordType::MajorAdd11:
        return {{{0, 4, 7, 17, 0}}, 4};
    case ChordType::MinorAdd11:
        return {{{0, 3, 7, 17, 0}}, 4};
    case ChordType::Dominant9:
        return {{{0, 4, 7, 10, 14}}, 5};
    case ChordType::Minor11:
        return {{{0, 3, 7, 10, 17}}, 5};
    case ChordType::Dominant7Sharp9:
        return {{{0, 4, 7, 10, 15}}, 5};
    case ChordType::Sus4Seven:
        return {{{0, 5, 7, 10, 0}}, 4};
    case ChordType::HalfDiminished7:
        return {{{0, 3, 6, 10, 0}}, 4};
    case ChordType::MinorMajor7:
        return {{{0, 3, 7, 11, 0}}, 4};
    case ChordType::Major13:
        return {{{0, 4, 7, 11, 14, 21}}, 6};
    case ChordType::SixNine:
        return {{{0, 4, 7, 9, 14}}, 5};
    case ChordType::Major7Sharp11:
        return {{{0, 4, 7, 11, 18}}, 5};
    case ChordType::Dominant13:
        return {{{0, 4, 7, 10, 14, 21}}, 6};
    case ChordType::Dominant7Flat9:
        return {{{0, 4, 7, 10, 13}}, 5};
    case ChordType::Dominant7Altered:
        return {{{0, 4, 6, 10, 13, 15}}, 6};
    }

    return {{{0, 4, 7, 0, 0}}, 3};
}

} // namespace

void Harmony::set_tonic_pitch_class(std::uint8_t pitch_class) noexcept {
    tonic_pitch_class_ = static_cast<std::uint8_t>(pitch_class % 12);
}

void Harmony::set_scale_family(ScaleFamily family) noexcept {
    scale_family_ = family;
}

void Harmony::set_octave(int octave) noexcept {
    octave_ = std::clamp(octave, -1, 8);
}

std::uint8_t Harmony::tonic_pitch_class() const noexcept {
    return tonic_pitch_class_;
}

ScaleFamily Harmony::scale_family() const noexcept {
    return scale_family_;
}

int Harmony::octave() const noexcept {
    return octave_;
}

Chord Harmony::chord_for_degree(std::uint8_t degree, ChordColor color, std::int8_t inversion) const {
    if (degree < 1 || degree > 7) {
        throw std::out_of_range("Chord degree must be in the range 1..7");
    }

    const std::size_t index = static_cast<std::size_t>(degree - 1);
    const auto& scale = scale_family_ == ScaleFamily::Major ? major_intervals : natural_minor_intervals;
    const auto& qualities = scale_family_ == ScaleFamily::Major ? major_qualities : natural_minor_qualities;
    const int scale_offset = scale[index];
    const int absolute_root = ((octave_ + 1) * 12) + tonic_pitch_class_ + scale_offset;
    const auto type = resolve_type(qualities[index], color);
    const auto formula = formula_for(type);

    Chord chord;
    chord.degree = degree;
    chord.root_pitch_class = static_cast<std::uint8_t>((tonic_pitch_class_ + scale_offset) % 12);
    chord.type = type;
    chord.note_count = formula.count;

    for (std::size_t i = 0; i < formula.count; ++i) {
        chord.midi_notes[i] = static_cast<std::uint8_t>(std::clamp(absolute_root + formula.intervals[i], 0, 127));
    }

    const std::size_t turns = formula.count == 0 ? 0 : static_cast<std::size_t>(std::abs(static_cast<int>(inversion))) % formula.count;
    for (std::size_t turn = 0; inversion > 0 && turn < turns; ++turn) {
        const auto lowest = chord.midi_notes[0];
        for (std::size_t i = 1; i < formula.count; ++i) {
            chord.midi_notes[i - 1] = chord.midi_notes[i];
        }
        chord.midi_notes[formula.count - 1] = static_cast<std::uint8_t>(std::min<int>(lowest + 12, 127));
    }
    for (std::size_t turn = 0; inversion < 0 && turn < turns; ++turn) {
        const auto highest = chord.midi_notes[formula.count - 1];
        for (std::size_t i = formula.count - 1; i > 0; --i) {
            chord.midi_notes[i] = chord.midi_notes[i - 1];
        }
        chord.midi_notes[0] = static_cast<std::uint8_t>(std::max<int>(static_cast<int>(highest) - 12, 0));
    }

    chord.name = pitch_class_name(chord.root_pitch_class);
    chord.name += chord_type_suffix(type);
    return chord;
}

Chord Harmony::stable_voicing_for_degree(
    std::uint8_t degree,
    ChordColor color,
    std::int8_t inversion) const {
    const auto target = chord_for_degree(degree, color, inversion);
    if (degree == 1) {
        return target;
    }
    const auto tonic_reference = chord_for_degree(1, ChordColor::Base, 0);
    return smoothest_voicing(target, tonic_reference);
}

Chord Harmony::smoothest_voicing(const Chord& target, const Chord& previous) {
    // The tonic is the register anchor. Returning degree 1 in root position
    // makes a cadence feel resolved and prevents repeated VII-I motion from
    // ratcheting the entire progression upward.
    if (target.degree == 1 || target.note_count == 0 || previous.note_count == 0) {
        return target;
    }

    Chord best = target;
    long best_score = std::numeric_limits<long>::max();

    for (std::size_t inversion = 0; inversion < target.note_count; ++inversion) {
        Chord inverted = target;
        for (std::size_t turn = 0; turn < inversion; ++turn) {
            const int lowest = inverted.midi_notes[0];
            for (std::size_t i = 1; i < inverted.note_count; ++i) {
                inverted.midi_notes[i - 1] = inverted.midi_notes[i];
            }
            inverted.midi_notes[inverted.note_count - 1] = static_cast<std::uint8_t>(std::min(lowest + 12, 127));
        }

        for (int octave_shift = -2; octave_shift <= 2; ++octave_shift) {
            Chord candidate = inverted;
            bool valid = true;
            for (std::size_t i = 0; i < candidate.note_count; ++i) {
                const int shifted = static_cast<int>(candidate.midi_notes[i]) + (octave_shift * 12);
                if (shifted < 0 || shifted > 127) {
                    valid = false;
                    break;
                }
                candidate.midi_notes[i] = static_cast<std::uint8_t>(shifted);
            }
            if (!valid) {
                continue;
            }

            int movement = 0;
            int largest_move = 0;
            if (candidate.note_count == previous.note_count) {
                for (std::size_t i = 0; i < candidate.note_count; ++i) {
                    const int distance = std::abs(
                        static_cast<int>(candidate.midi_notes[i]) - static_cast<int>(previous.midi_notes[i]));
                    movement += distance;
                    largest_move = std::max(largest_move, distance);
                }
            } else {
                // Extended colors can add a fourth voice. A symmetric nearest-
                // voice score keeps both the old and new chord tightly grouped.
                for (std::size_t i = 0; i < candidate.note_count; ++i) {
                    int nearest = 127;
                    for (std::size_t j = 0; j < previous.note_count; ++j) {
                        nearest = std::min(nearest, std::abs(
                            static_cast<int>(candidate.midi_notes[i]) - static_cast<int>(previous.midi_notes[j])));
                    }
                    movement += nearest;
                    largest_move = std::max(largest_move, nearest);
                }
                for (std::size_t i = 0; i < previous.note_count; ++i) {
                    int nearest = 127;
                    for (std::size_t j = 0; j < candidate.note_count; ++j) {
                        nearest = std::min(nearest, std::abs(
                            static_cast<int>(previous.midi_notes[i]) - static_cast<int>(candidate.midi_notes[j])));
                    }
                    movement += nearest;
                    largest_move = std::max(largest_move, nearest);
                }
            }

            int candidate_sum = 0;
            int previous_sum = 0;
            int comfort_penalty = 0;
            for (std::size_t i = 0; i < candidate.note_count; ++i) {
                const int note = candidate.midi_notes[i];
                candidate_sum += note;
                if (note < 48) {
                    comfort_penalty += 48 - note;
                } else if (note > 84) {
                    comfort_penalty += note - 84;
                }
            }
            for (std::size_t i = 0; i < previous.note_count; ++i) {
                previous_sum += previous.midi_notes[i];
            }
            const int center_distance = std::abs(
                (candidate_sum * static_cast<int>(previous.note_count)) -
                (previous_sum * static_cast<int>(candidate.note_count)));
            const long score = (static_cast<long>(movement) * 1000L) +
                (static_cast<long>(largest_move) * 100L) + center_distance +
                (static_cast<long>(comfort_penalty) * 10L);
            if (score < best_score) {
                best_score = score;
                best = candidate;
            }
        }
    }
    return best;
}

const char* Harmony::pitch_class_name(std::uint8_t pitch_class) noexcept {
    constexpr std::array<const char*, 12> names{
        "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B",
    };
    return names[pitch_class % 12];
}

const char* Harmony::chord_type_suffix(ChordType type) noexcept {
    switch (type) {
    case ChordType::Major:
        return "";
    case ChordType::Minor:
        return "m";
    case ChordType::Diminished:
        return "dim";
    case ChordType::Augmented:
        return "aug";
    case ChordType::Dominant7:
        return "7";
    case ChordType::Major7:
        return "maj7";
    case ChordType::Minor7:
        return "m7";
    case ChordType::Major6:
        return "6";
    case ChordType::Sus2:
        return "sus2";
    case ChordType::Sus4:
        return "sus4";
    case ChordType::MajorAdd9:
        return "add9";
    case ChordType::MinorAdd9:
        return "m(add9)";
    case ChordType::MajorAdd11:
        return "add11";
    case ChordType::MinorAdd11:
        return "m(add11)";
    case ChordType::Dominant9:
        return "9";
    case ChordType::Minor11:
        return "m11";
    case ChordType::Dominant7Sharp9:
        return "7#9";
    case ChordType::Sus4Seven:
        return "7sus4";
    case ChordType::HalfDiminished7:
        return "m7b5";
    case ChordType::MinorMajor7:
        return "m(maj7)";
    case ChordType::Major13:
        return "maj13";
    case ChordType::SixNine:
        return "6/9";
    case ChordType::Major7Sharp11:
        return "maj7#11";
    case ChordType::Dominant13:
        return "13";
    case ChordType::Dominant7Flat9:
        return "7b9";
    case ChordType::Dominant7Altered:
        return "7alt";
    }
    return "";
}

} // namespace chord_lover
