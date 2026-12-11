#include "chord_lover/harmony.hpp"
#include "chord_lover/synth_engine.hpp"
#include "chord_lover/wav_recorder.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

namespace {

int failures = 0;

void check(bool condition, const std::string& message) {
    if (!condition) {
        std::cerr << "FAIL: " << message << '\n';
        ++failures;
    }
}

bool same_notes(const chord_lover::Chord& left, const chord_lover::Chord& right) {
    if (left.note_count != right.note_count) {
        return false;
    }
    for (std::size_t i = 0; i < left.note_count; ++i) {
        if (left.midi_notes[i] != right.midi_notes[i]) {
            return false;
        }
    }
    return true;
}

template <std::size_t N>
float rms(const std::array<float, N>& samples, std::size_t first = 0, std::size_t count = N) {
    const auto end = std::min(N, first + count);
    double sum = 0.0;
    for (std::size_t index = first; index < end; ++index) {
        sum += static_cast<double>(samples[index]) * samples[index];
    }
    return static_cast<float>(std::sqrt(sum / static_cast<double>(std::max<std::size_t>(1, end - first))));
}

float rms(const std::vector<float>& samples, std::size_t first, std::size_t count) {
    const auto end = std::min(samples.size(), first + count);
    double sum = 0.0;
    for (std::size_t index = first; index < end; ++index) {
        sum += static_cast<double>(samples[index]) * samples[index];
    }
    return static_cast<float>(std::sqrt(
        sum / static_cast<double>(std::max<std::size_t>(1, end - first))));
}

template <std::size_t N>
void check_notes(const chord_lover::Chord& chord, const std::array<int, N>& expected, const std::string& message) {
    check(chord.note_count == N, message + " note count");
    for (std::size_t i = 0; i < std::min(chord.note_count, N); ++i) {
        check(chord.midi_notes[i] == expected[i], message + " note " + std::to_string(i));
    }
}

void harmony_tests() {
    chord_lover::Harmony harmony;
    harmony.set_tonic_pitch_class(0);
    harmony.set_scale_family(chord_lover::ScaleFamily::Major);
    harmony.set_octave(4);

    const auto c_major = harmony.chord_for_degree(1);
    check(c_major.name == "C", "degree 1 in C major is named C");
    check_notes(c_major, std::array<int, 3>{60, 64, 67}, "C major");

    const auto d_minor = harmony.chord_for_degree(2);
    check(d_minor.name == "Dm", "degree 2 in C major is named Dm");
    check_notes(d_minor, std::array<int, 3>{62, 65, 69}, "D minor");

    const auto b_dim = harmony.chord_for_degree(7);
    check(b_dim.name == "Bdim", "degree 7 in C major is named Bdim");
    check_notes(b_dim, std::array<int, 3>{71, 74, 77}, "B diminished");

    const auto g7 = harmony.chord_for_degree(5, chord_lover::ChordColor::Dominant7);
    check(g7.name == "G7", "dominant color names G7");
    check_notes(g7, std::array<int, 4>{67, 71, 74, 77}, "G7");

    const auto am_add9 = harmony.chord_for_degree(6, chord_lover::ChordColor::Ninth);
    check(am_add9.name == "Am(add9)", "minor ninth color preserves minor quality");
    check_notes(am_add9, std::array<int, 4>{69, 72, 76, 83}, "Am add9");

    const auto c_dominant9 = harmony.chord_for_degree(1, chord_lover::ChordColor::ExtendedDominant9);
    check(c_dominant9.name == "C9", "Extended bank exposes dominant ninth color");
    check_notes(c_dominant9, std::array<int, 5>{60, 64, 67, 70, 74}, "C dominant ninth");
    const auto c_half_diminished = harmony.chord_for_degree(
        1, chord_lover::ChordColor::ExtendedHalfDiminished7);
    check(c_half_diminished.name == "Cm7b5", "Extended bank exposes half-diminished color");
    check_notes(c_half_diminished, std::array<int, 4>{60, 63, 66, 70}, "C half diminished");
    const auto c_major13 = harmony.chord_for_degree(1, chord_lover::ChordColor::ChromaticMajor13);
    check(c_major13.name == "Cmaj13", "Chromatic bank exposes major thirteenth color");
    check_notes(c_major13, std::array<int, 6>{60, 64, 67, 71, 74, 81}, "C major thirteenth");
    const auto c_altered = harmony.chord_for_degree(
        1, chord_lover::ChordColor::ChromaticDominant7Altered);
    check(c_altered.name == "C7alt", "Chromatic bank exposes altered dominant color");
    check_notes(c_altered, std::array<int, 6>{60, 64, 66, 70, 73, 75}, "C altered dominant");

    const auto c_first_inversion = harmony.chord_for_degree(1, chord_lover::ChordColor::Base, 1);
    check_notes(c_first_inversion, std::array<int, 3>{64, 67, 72}, "C first inversion");
    const auto c_negative_first = harmony.chord_for_degree(1, chord_lover::ChordColor::Base, -1);
    check_notes(c_negative_first, std::array<int, 3>{55, 60, 64}, "C negative first inversion");
    const auto c_negative_second = harmony.chord_for_degree(1, chord_lover::ChordColor::Base, -2);
    check_notes(c_negative_second, std::array<int, 3>{52, 55, 60}, "C negative second inversion");

    const auto g_major = harmony.chord_for_degree(5);
    const auto smooth_g = chord_lover::Harmony::smoothest_voicing(g_major, c_major);
    check_notes(smooth_g, std::array<int, 3>{59, 62, 67}, "C to G smooth voice leading");

    const auto a_minor_in_c = harmony.chord_for_degree(6);
    const auto smooth_am = chord_lover::Harmony::smoothest_voicing(a_minor_in_c, c_major);
    check_notes(smooth_am, std::array<int, 3>{60, 64, 69}, "C to Am smooth voice leading");

    auto cadence_previous = b_dim;
    for (int repetition = 0; repetition < 8; ++repetition) {
        const auto resolved_tonic = chord_lover::Harmony::smoothest_voicing(c_major, cadence_previous);
        check_notes(resolved_tonic, std::array<int, 3>{60, 64, 67}, "repeated VII-I resolves to tonic root position");
        cadence_previous = chord_lover::Harmony::smoothest_voicing(b_dim, resolved_tonic);
    }

    const auto stable_iii = harmony.stable_voicing_for_degree(3);
    check_notes(stable_iii, std::array<int, 3>{59, 64, 67}, "stable degree III voicing");
    constexpr std::array<std::uint8_t, 12> degree_sequence{1, 3, 2, 3, 7, 3, 4, 3, 6, 3, 5, 3};
    for (const auto degree : degree_sequence) {
        const auto voiced = harmony.stable_voicing_for_degree(degree);
        if (degree == 3) {
            check(same_notes(voiced, stable_iii), "degree III is identical regardless of the preceding degree");
        }
    }

    harmony.set_scale_family(chord_lover::ScaleFamily::NaturalMinor);
    const auto a_minor_from_c = harmony.chord_for_degree(1);
    check(a_minor_from_c.name == "Cm", "natural minor tonic follows selected tonic");
    check_notes(a_minor_from_c, std::array<int, 3>{60, 63, 67}, "C natural-minor tonic");

    harmony.set_tonic_pitch_class(9);
    const auto a_minor = harmony.chord_for_degree(1);
    check(a_minor.name == "Am", "A natural minor tonic is Am");
    check_notes(a_minor, std::array<int, 3>{69, 72, 76}, "A minor");
}

void synth_tests() {
    constexpr std::size_t frames = 4800;
    std::array<float, frames * 2> buffer{};
    chord_lover::SynthEngine synth(48000.0);

    synth.set_voice_leading(true);
    const auto iii_before_playing = synth.chord_for_degree(3);
    check(synth.chord_on(2), "voice-led degree II event accepted");
    check(synth.chord_off(2), "voice-led degree II release accepted");
    const auto iii_after_degree_ii = synth.chord_for_degree(3);
    check(same_notes(iii_before_playing, iii_after_degree_ii), "engine voicing does not depend on chord history");
    const auto manual_first_inversion = synth.chord_for_degree(1, chord_lover::ChordColor::Base, 1);
    check_notes(manual_first_inversion, std::array<int, 3>{64, 67, 72},
        "manual inversion overrides automatic voice leading for that degree");

    synth.set_chord_note_count(6);
    const auto expanded_c = synth.chord_for_degree(1);
    check_notes(expanded_c, std::array<int, 6>{60, 64, 67, 72, 76, 79},
        "chord note count repeats the stable voicing upward");
    synth.set_chord_note_count(3);
    synth.set_chord_humanize_ms(18.0f);
    check(std::abs(synth.chord_humanize_ms() - 18.0f) < 0.001f,
        "chord humanize window reaches the native engine");
    const auto natural_major13 = synth.chord_for_degree(1, chord_lover::ChordColor::ChromaticMajor13);
    check(natural_major13.note_count == 6,
        "a low chord-note setting never removes required tones from an extended chord");

    check(synth.chord_on(1), "chord-on event accepted");
    synth.render(buffer.data(), frames);

    const auto peak = std::max_element(buffer.begin(), buffer.end(), [](float left, float right) {
        return std::abs(left) < std::abs(right);
    });
    check(peak != buffer.end() && std::abs(*peak) > 0.01f, "rendered chord contains audible signal");
    check(std::all_of(buffer.begin(), buffer.end(), [](float sample) {
        return std::isfinite(sample) && std::abs(sample) <= 1.0f;
    }), "rendered samples are finite and bounded");

    check(synth.chord_off(1), "chord-off event accepted");
    for (int i = 0; i < 5; ++i) {
        synth.render(buffer.data(), frames);
    }
    const auto tail_peak = std::max_element(buffer.begin(), buffer.end(), [](float left, float right) {
        return std::abs(left) < std::abs(right);
    });
    check(tail_peak != buffer.end() && std::abs(*tail_peak) < 0.0001f, "release envelope reaches silence");
    check(synth.dropped_event_count() == 0, "normal playing drops no control events");

    chord_lover::SynthEngine strummed(48000.0);
    const auto low_root = strummed.strum_chord_for_degree(
        1, chord_lover::ChordColor::Base, 0, 6, 0.0f);
    check(low_root.note_count == 6 && low_root.midi_notes[0] == 60 && low_root.midi_notes[5] == 79,
        "zero tone offset places the root on the lowest virtual string");
    const auto centered_root = strummed.strum_chord_for_degree(
        1, chord_lover::ChordColor::Base, 0, 6, 0.5f);
    check(centered_root.note_count == 6 &&
        centered_root.midi_notes[0] == 48 &&
        centered_root.midi_notes[1] == 52 &&
        centered_root.midi_notes[2] == 55 &&
        centered_root.midi_notes[3] == 60 &&
        centered_root.midi_notes[4] == 64 &&
        centered_root.midi_notes[5] == 67,
        "midpoint tone offset surrounds the centered root with lower and upper chord tones");
    const auto high_root = strummed.strum_chord_for_degree(
        1, chord_lover::ChordColor::Base, 0, 6, 1.0f);
    check(high_root.note_count == 6 && high_root.midi_notes[5] == 60,
        "maximum tone offset places the root on the highest virtual string");
    check(strummed.chord_strum_note(1, 0), "strum accepts the root chord tone");
    strummed.render(buffer.data(), 1024);
    check(rms(buffer, 0, 2048) > 0.001f, "a single strummed chord tone renders audio");
    check(strummed.chord_strum_note(1, 1), "strum accepts the next chord tone");
    check(strummed.active_strum_note_count(1) == 1,
        "Mono strum keeps exactly one virtual string active");
    check(strummed.chord_strum_note(1, 1), "repeated passes retrigger a strummed tone");
    check(strummed.chord_strum_note(1, 11, chord_lover::ChordColor::Base, 0.85f, 0, 12),
        "strum expands chord tones across twelve virtual strings");
    check(!strummed.chord_strum_note(1, 12, chord_lover::ChordColor::Base, 0.85f, 0, 12),
        "strum rejects a virtual string beyond the configured count");
    check(!strummed.chord_strum_note(1, 9), "strum rejects a note index outside the chord");
    check(strummed.chord_off(1), "strummed chord tones release together");
    check(strummed.dropped_event_count() == 0, "strumming drops no control events");

    chord_lover::SynthEngine poly_strummed(48000.0);
    check(poly_strummed.chord_strum_note(
        1, 1, chord_lover::ChordColor::Base, 0.85f, 0, 6, 0.5f, true),
        "Poly strum accepts its first virtual string");
    poly_strummed.render(buffer.data(), 128);
    check(poly_strummed.chord_strum_note(
        1, 4, chord_lover::ChordColor::Base, 0.85f, 0, 6, 0.5f, true),
        "Poly strum accepts another virtual string");
    check(poly_strummed.active_strum_note_count(1) == 1,
        "Poly strum holds only its newest virtual string");
    poly_strummed.render(buffer.data(), 128);
    check(poly_strummed.sounding_voice_count() == 2,
        "the preceding Poly string remains audible only as a release tail");
    check(poly_strummed.chord_off(1), "Poly strum releases its foreground string");

    poly_strummed.set_max_voice_count(2);
    poly_strummed.render(buffer.data(), 1);
    check(poly_strummed.max_voice_count() == 2, "runtime polyphony limit accepts a lower voice count");
    check(poly_strummed.chord_strum_note(
        2, 0, chord_lover::ChordColor::Base, 0.85f, 0, 6, 0.5f, true),
        "voice-limited engine accepts another strummed note");
    poly_strummed.render(buffer.data(), 128);
    check(poly_strummed.sounding_voice_count() <= 2,
        "runtime polyphony limit caps concurrent sounding voices");
    poly_strummed.set_max_voice_count(64);
    check(poly_strummed.max_voice_count() == 64, "runtime polyphony limit supports 64 voices");
}

void sound_design_tests() {
    constexpr std::size_t frames = 4096;
    std::array<float, frames * 2> buffer{};

    for (const auto waveform : {
             chord_lover::Waveform::Sine,
             chord_lover::Waveform::Saw,
             chord_lover::Waveform::Triangle,
             chord_lover::Waveform::Square}) {
        chord_lover::SynthEngine synth(48000.0);
        synth.set_waveform(waveform);
        check(synth.chord_on(1), "sound-design waveform chord event accepted");
        synth.render(buffer.data(), frames);
        const auto peak = std::max_element(buffer.begin(), buffer.end(), [](float left, float right) {
            return std::abs(left) < std::abs(right);
        });
        check(peak != buffer.end() && std::abs(*peak) > 0.005f, "every selectable waveform renders audio");
        check(std::all_of(buffer.begin(), buffer.end(), [](float sample) {
            return std::isfinite(sample) && std::abs(sample) <= 1.0f;
        }), "every selectable waveform remains finite and bounded");
    }

    std::array<float, frames * 2> generic_reference{};
    chord_lover::SynthEngine generic_model(48000.0);
    check(generic_model.chord_on(1), "generic spectral reference accepts a chord");
    generic_model.render(generic_reference.data(), frames);
    for (const auto model : {
             chord_lover::InstrumentModel::PluckedString,
             chord_lover::InstrumentModel::HammeredString,
             chord_lover::InstrumentModel::Flute,
             chord_lover::InstrumentModel::Brass,
             chord_lover::InstrumentModel::Reed,
             chord_lover::InstrumentModel::Mallet,
             chord_lover::InstrumentModel::ElectricPiano,
             chord_lover::InstrumentModel::Tonewheel,
             chord_lover::InstrumentModel::Harp}) {
        chord_lover::SynthEngine modeled(48000.0);
        modeled.set_instrument_model(model);
        check(modeled.chord_on(1), "instrument spectral model accepts a chord");
        std::array<float, frames * 2> modeled_buffer{};
        modeled.render(modeled_buffer.data(), frames);
        double difference = 0.0;
        for (std::size_t index = 0; index < modeled_buffer.size(); ++index) {
            difference += std::abs(modeled_buffer[index] - generic_reference[index]);
        }
        difference /= static_cast<double>(modeled_buffer.size());
        check(difference > 0.003, "instrument spectral model is audibly distinct from a raw oscillator");
        check(rms(modeled_buffer) > 0.002f, "instrument spectral model remains audible");
        check(std::all_of(modeled_buffer.begin(), modeled_buffer.end(), [](float sample) {
            return std::isfinite(sample) && std::abs(sample) <= 1.0f;
        }), "instrument spectral model remains finite and limiter-bounded");
    }

    chord_lover::SynthEngine guitar(48000.0);
    auto guitar_patch = guitar.patch();
    guitar_patch.oscillator.instrument_model = chord_lover::InstrumentModel::PluckedString;
    guitar_patch.oscillator.harmonic_mix = 0.72f;
    guitar_patch.oscillator.noise_mix = 0.03f;
    guitar_patch.envelope.attack_seconds = 0.001f;
    guitar_patch.envelope.decay_seconds = 3.0f;
    guitar_patch.envelope.sustain_level = 0.0f;
    guitar_patch.filter.cutoff_hz = 12000.0f;
    guitar.set_patch(guitar_patch);
    check(guitar.chord_on(1), "physical plucked-string model accepts a chord");
    std::array<float, 24000 * 2> guitar_buffer{};
    guitar.render(guitar_buffer.data(), 24000);
    const auto section_rms = [&](std::size_t first_frame, std::size_t frame_count) {
        double energy = 0.0;
        for (std::size_t frame = first_frame; frame < first_frame + frame_count; ++frame) {
            const float mono = 0.5f * (guitar_buffer[frame * 2] + guitar_buffer[(frame * 2) + 1]);
            energy += static_cast<double>(mono) * mono;
        }
        return static_cast<float>(std::sqrt(energy / static_cast<double>(frame_count)));
    };
    const float guitar_onset = section_rms(128, 4096);
    const float guitar_tail = section_rms(19000, 4096);
    check(guitar_onset > 0.003f, "physical plucked string has an audible excitation");
    check(guitar_tail > 0.0002f && guitar_tail < guitar_onset,
        "physical plucked string rings out and naturally loses energy");
    check(std::all_of(guitar_buffer.begin(), guitar_buffer.end(), [](float sample) {
        return std::isfinite(sample) && std::abs(sample) <= 1.0f;
    }), "physical string and guitar-body resonators remain stable and bounded");

    for (const auto repeated_model : {
             chord_lover::InstrumentModel::PluckedString,
             chord_lover::InstrumentModel::Harp,
             chord_lover::InstrumentModel::Mallet}) {
        chord_lover::SynthEngine repeated(48000.0);
        auto repeated_patch = repeated.patch();
        repeated_patch.oscillator.instrument_model = repeated_model;
        repeated_patch.oscillator.harmonic_mix = 0.72f;
        repeated_patch.envelope.attack_seconds = 0.001f;
        repeated_patch.envelope.decay_seconds = 0.06f;
        repeated_patch.envelope.sustain_level = 0.0f;
        repeated_patch.envelope.release_seconds = 0.4f;
        repeated.set_patch(repeated_patch);
        check(repeated.chord_on(1), "decaying instrument accepts its first chord trigger");
        std::array<float, 4096 * 2> first_strike{};
        repeated.render(first_strike.data(), 4096);
        const float first_strike_rms = rms(first_strike);

        // Match pattern mode's event ordering: the release and next step are
        // queued before the audio callback consumes either event.
        check(repeated.chord_off(1), "decaying instrument accepts an immediate pattern release");
        check(repeated.chord_on(1), "decaying instrument accepts an immediate repeated pattern step");
        std::array<float, 4096 * 2> repeated_strike{};
        repeated.render(repeated_strike.data(), 4096);
        check(rms(repeated_strike) > first_strike_rms * 0.45f,
            "release-to-note-on re-excites every decaying physical voice");
        check(std::all_of(repeated_strike.begin(), repeated_strike.end(), [](float sample) {
            return std::isfinite(sample) && std::abs(sample) <= 1.0f;
        }), "rapid physical-model retriggers remain stable and limiter-bounded");
    }

    for (const auto smooth_model : {
             chord_lover::InstrumentModel::Generic,
             chord_lover::InstrumentModel::PluckedString,
             chord_lover::InstrumentModel::Flute,
             chord_lover::InstrumentModel::Brass,
             chord_lover::InstrumentModel::Reed,
             chord_lover::InstrumentModel::Mallet}) {
        auto smooth_retrigger = std::make_unique<chord_lover::SynthEngine>(48000.0);
        auto smooth_patch = smooth_retrigger->patch();
        smooth_patch.oscillator.instrument_model = smooth_model;
        smooth_patch.oscillator.waveform = chord_lover::Waveform::Triangle;
        smooth_patch.oscillator.harmonic_mix = 0.72f;
        smooth_patch.oscillator.noise_mix = 0.18f;
        smooth_patch.envelope.attack_seconds = 0.004f;
        smooth_patch.envelope.decay_seconds = 0.12f;
        smooth_patch.envelope.sustain_level = 0.82f;
        smooth_patch.envelope.release_seconds = 0.24f;
        smooth_patch.filter.cutoff_hz = 12000.0f;
        smooth_patch.filter.resonance = 0.08f;
        smooth_patch.synth_level = 0.72f;
        smooth_retrigger->set_patch(smooth_patch);
        check(smooth_retrigger->chord_on(1), "de-click model accepts its first chord");
        std::array<float, 2> edge_frame{};
        float before_retrigger = 0.0f;
        for (std::size_t frame = 0; frame < 12000; ++frame) {
            smooth_retrigger->render(edge_frame.data(), 1);
            before_retrigger = edge_frame[0];
            if (std::abs(before_retrigger) > 0.015f) {
                break;
            }
        }
        check(std::abs(before_retrigger) > 0.01f,
            "de-click model reaches an audible level before retriggering");
        check(smooth_retrigger->chord_off(1), "de-click model accepts immediate release");
        check(smooth_retrigger->chord_on(1), "de-click model accepts immediate retrigger");
        smooth_retrigger->render(edge_frame.data(), 1);
        check(std::abs(edge_frame[0] - before_retrigger) < 0.10f,
            "retrigger continuity tail prevents a crack-sized waveform jump");
    }

    chord_lover::SynthEngine sanitized(48000.0);
    chord_lover::SynthPatch unsafe;
    unsafe.oscillator.harmonic_mix = 4.0f;
    unsafe.oscillator.drift_cents = 80.0f;
    unsafe.oscillator.glide_seconds = 9.0f;
    unsafe.filter.cutoff_hz = -200.0f;
    unsafe.filter.resonance = 3.0f;
    unsafe.envelope.attack_seconds = 0.0f;
    unsafe.filter_envelope.release_seconds = 40.0f;
    unsafe.lfo2.amount = 4.0f;
    unsafe.effects.delay_feedback = 2.0f;
    unsafe.effects.tremolo_depth = 4.0f;
    unsafe.effects.eq_low_hz = 10.0f;
    unsafe.effects.eq_mid_hz = 12000.0f;
    unsafe.effects.eq_high_hz = 30000.0f;
    sanitized.set_patch(unsafe);
    const auto safe = sanitized.patch();
    check(safe.oscillator.harmonic_mix == 1.0f, "harmonic blend is clamped");
    check(safe.oscillator.drift_cents == 25.0f, "oscillator drift is clamped to a musical range");
    check(safe.oscillator.glide_seconds == 2.0f, "glide time is clamped");
    check(safe.filter.cutoff_hz == 40.0f, "filter cutoff is clamped");
    check(safe.filter.resonance == 0.95f, "filter resonance is clamped");
    check(safe.envelope.attack_seconds == 0.001f, "attack time is clamped");
    check(safe.filter_envelope.release_seconds == 20.0f, "filter envelope is sanitized independently");
    check(safe.lfo2.amount == 1.0f, "second LFO amount is clamped");
    check(safe.effects.delay_feedback == 0.88f, "delay feedback is clamped below instability");
    check(safe.effects.tremolo_depth == 1.0f, "tremolo depth is clamped");
    check(safe.effects.eq_low_hz == 60.0f && safe.effects.eq_mid_hz == 6000.0f &&
        safe.effects.eq_high_hz == 18000.0f, "movable EQ bands stay in musical frequency ranges");

    chord_lover::SynthEngine spatial(48000.0);
    chord_lover::EffectsSettings effects;
    effects.chorus_mix = 0.6f;
    effects.chorus_rate_hz = 0.8f;
    effects.chorus_depth_ms = 8.0f;
    effects.delay_mix = 0.25f;
    effects.delay_seconds = 0.04f;
    effects.delay_feedback = 0.3f;
    effects.reverb_mix = 0.3f;
    spatial.set_effects(effects);
    check(spatial.chord_on(1), "effected chord event accepted");
    spatial.render(buffer.data(), frames);
    bool stereo_difference = false;
    for (std::size_t frame = 0; frame < frames; ++frame) {
        stereo_difference = stereo_difference || std::abs(buffer[frame * 2] - buffer[frame * 2 + 1]) > 0.00001f;
    }
    check(stereo_difference, "chorus, delay, and reverb create a stereo image");

    chord_lover::SynthEngine clean_sine(48000.0);
    clean_sine.set_master_gain(1.0f);
    clean_sine.set_waveform(chord_lover::Waveform::Sine);
    check(clean_sine.chord_on(1), "first clean sine chord accepted");
    check(clean_sine.chord_on(4), "second clean sine chord accepted");
    check(clean_sine.chord_on(6), "third clean sine chord accepted");
    clean_sine.render(buffer.data(), frames);
    const auto clean_peak = std::max_element(buffer.begin(), buffer.end(), [](float left, float right) {
        return std::abs(left) < std::abs(right);
    });
    check(clean_peak != buffer.end() && std::abs(*clean_peak) < 0.90f,
        "coherent sine chords retain clean unity-gain headroom");

    chord_lover::SynthEngine transition(48000.0);
    chord_lover::EnvelopeSettings transition_envelope;
    transition_envelope.attack_seconds = 0.001f;
    transition_envelope.decay_seconds = 0.001f;
    transition_envelope.sustain_level = 1.0f;
    transition_envelope.release_seconds = 0.2f;
    transition.set_envelope(transition_envelope);
    transition.set_master_gain(1.0f);
    transition.set_waveform(chord_lover::Waveform::Sine);
    check(transition.chord_on(1), "transition source chord accepted");
    transition.render(buffer.data(), frames);
    std::array<float, 2> transition_frame{};
    float before_transition = 0.0f;
    for (int sample = 0; sample < 48000; ++sample) {
        transition.render(transition_frame.data(), 1);
        before_transition = transition_frame[0];
        if (std::abs(before_transition) > 0.30f) {
            break;
        }
    }
    check(std::abs(before_transition) > 0.30f, "transition test reaches an audible waveform peak");
    check(transition.chord_on(4), "overlapping destination chord accepted");
    transition.render(transition_frame.data(), 1);
    check(std::abs(transition_frame[0] - before_transition) < 0.06f,
        "adding a chord does not zipper the active-voice normalization");

    chord_lover::SynthEngine legato_color(48000.0);
    chord_lover::EnvelopeSettings slow_attack;
    slow_attack.attack_seconds = 0.5f;
    slow_attack.decay_seconds = 0.2f;
    slow_attack.sustain_level = 0.75f;
    slow_attack.release_seconds = 0.3f;
    legato_color.set_envelope(slow_attack);
    check(legato_color.chord_on(1), "legato color source chord accepted");
    legato_color.render(buffer.data(), frames);
    const float before_morph_rms = rms(buffer, buffer.size() - 2048, 2048);
    check(legato_color.chord_morph(1, chord_lover::ChordColor::MajorMinor),
        "held chord accepts a color morph");
    legato_color.render(buffer.data(), 1024);
    const float after_morph_rms = rms(buffer, 0, 2048);
    check(after_morph_rms > before_morph_rms * 0.35f,
        "color morph preserves the held envelope instead of restarting attack");
    check(legato_color.chord_off(1), "morphed chord releases using its new notes");

    std::array<float, frames * 2> low_pass{};
    std::array<float, frames * 2> high_pass{};
    std::array<float, frames * 2> band_pass{};
    const auto render_filter = [&](chord_lover::FilterMode mode, auto& destination) {
        chord_lover::SynthEngine filtered(48000.0);
        chord_lover::FilterSettings filter;
        filter.mode = mode;
        filter.cutoff_hz = 500.0f;
        filter.resonance = 0.25f;
        filtered.set_filter(filter);
        (void)filtered.chord_on(1);
        filtered.render(destination.data(), frames);
    };
    render_filter(chord_lover::FilterMode::LowPass, low_pass);
    render_filter(chord_lover::FilterMode::HighPass, high_pass);
    render_filter(chord_lover::FilterMode::BandPass, band_pass);
    check(rms(low_pass) > 0.001f && rms(high_pass) > 0.001f && rms(band_pass) > 0.001f,
        "all three filter modes render audible output");
    check(std::abs(rms(low_pass) - rms(high_pass)) > 0.002f,
        "low-pass and high-pass modes produce distinct spectra");
    check(std::abs(rms(band_pass) - rms(high_pass)) > 0.002f,
        "band-pass mode produces a distinct spectrum");

    for (const auto waveform : {
             chord_lover::LfoWaveform::Sine,
             chord_lover::LfoWaveform::Triangle,
             chord_lover::LfoWaveform::Square,
             chord_lover::LfoWaveform::Saw,
             chord_lover::LfoWaveform::Random}) {
        chord_lover::SynthEngine modulated(48000.0);
        chord_lover::LfoSettings lfo1;
        lfo1.waveform = waveform;
        lfo1.destination = chord_lover::LfoDestination::Filter;
        lfo1.amount = 0.4f;
        lfo1.rate_hz = 8.0f;
        chord_lover::LfoSettings lfo2;
        lfo2.waveform = waveform;
        lfo2.destination = chord_lover::LfoDestination::Timbre;
        lfo2.amount = 0.5f;
        lfo2.rate_hz = 3.0f;
        lfo2.retrigger = false;
        modulated.set_lfo(lfo1);
        modulated.set_lfo2(lfo2);
        (void)modulated.chord_on(1);
        modulated.render(buffer.data(), frames);
        check(std::all_of(buffer.begin(), buffer.end(), [](float sample) {
            return std::isfinite(sample) && std::abs(sample) <= 1.0f;
        }), "both LFOs remain finite and bounded for every waveform");
    }

    chord_lover::SynthEngine tremolo(48000.0);
    chord_lover::EffectsSettings tremolo_effect;
    tremolo_effect.tremolo_depth = 1.0f;
    tremolo_effect.tremolo_rate_hz = 5.0f;
    tremolo.set_effects(tremolo_effect);
    (void)tremolo.chord_on(1);
    tremolo.render(buffer.data(), frames);
    check(rms(buffer, 0, 1200) > rms(buffer, 3600, 1200) * 1.35f,
        "tremolo depth creates audible level modulation");

    for (const auto type : {
             chord_lover::ReverbType::Room,
             chord_lover::ReverbType::Hall,
             chord_lover::ReverbType::Ambient}) {
        chord_lover::SynthEngine reverberated(48000.0);
        chord_lover::EffectsSettings reverb;
        reverb.reverb_type = type;
        reverb.reverb_mix = 0.45f;
        reverb.reverb_size = 0.7f;
        reverb.reverb_decay_ms = 2400.0f;
        reverb.reverb_pre_delay_ms = 28.0f;
        reverb.reverb_low_cut_hz = 95.0f;
        reverb.reverb_high_cut_hz = 10500.0f;
        reverb.reverb_tone = 0.62f;
        reverb.reverb_gain_db = -1.5f;
        reverb.reverb_late_reflections = true;
        reverberated.set_effects(reverb);
        const auto stored = reverberated.patch().effects;
        check(std::abs(stored.reverb_decay_ms - 2400.0f) < 0.01f &&
                std::abs(stored.reverb_pre_delay_ms - 28.0f) < 0.01f &&
                std::abs(stored.reverb_low_cut_hz - 95.0f) < 0.01f &&
                std::abs(stored.reverb_high_cut_hz - 10500.0f) < 0.01f &&
                std::abs(stored.reverb_tone - 0.62f) < 0.001f &&
                std::abs(stored.reverb_gain_db + 1.5f) < 0.001f &&
                stored.reverb_late_reflections,
            "expanded reverb parameters survive patch sanitization");
        (void)reverberated.chord_on(1);
        reverberated.render(buffer.data(), frames);
        check(std::all_of(buffer.begin(), buffer.end(), [](float sample) { return std::isfinite(sample); }),
            "every reverb type remains finite");
    }

    chord_lover::EffectsSettings early_reverb;
    early_reverb.reverb_mix = 0.75f;
    early_reverb.reverb_decay_ms = 2200.0f;
    early_reverb.reverb_pre_delay_ms = 0.0f;
    early_reverb.reverb_low_cut_hz = 20.0f;
    early_reverb.reverb_high_cut_hz = 20000.0f;
    early_reverb.reverb_late_reflections = false;
    chord_lover::EffectsSettings late_reverb = early_reverb;
    late_reverb.reverb_late_reflections = true;
    auto early_engine = std::make_unique<chord_lover::SynthEngine>(48000.0);
    auto late_engine = std::make_unique<chord_lover::SynthEngine>(48000.0);
    early_engine->set_effects(early_reverb);
    late_engine->set_effects(late_reverb);
    std::array<float, frames * 2> early_output{};
    std::array<float, frames * 2> late_output{};
    (void)early_engine->chord_on(1);
    (void)late_engine->chord_on(1);
    early_engine->render(early_output.data(), frames);
    late_engine->render(late_output.data(), frames);
    double reflection_difference = 0.0;
    for (std::size_t index = 0; index < early_output.size(); ++index) {
        reflection_difference += std::abs(early_output[index] - late_output[index]);
    }
    check(reflection_difference > 1.0,
        "early/late reverb toggle changes reflection emphasis");

    chord_lover::EnvelopeSettings short_release;
    short_release.attack_seconds = 0.001f;
    short_release.decay_seconds = 0.01f;
    short_release.sustain_level = 0.5f;
    short_release.release_seconds = 0.01f;
    auto short_tail = std::make_unique<chord_lover::SynthEngine>(48000.0);
    auto long_tail = std::make_unique<chord_lover::SynthEngine>(48000.0);
    auto short_settings = late_reverb;
    short_settings.reverb_decay_ms = 180.0f;
    auto long_settings = late_reverb;
    long_settings.reverb_decay_ms = 4000.0f;
    short_tail->set_envelope(short_release);
    long_tail->set_envelope(short_release);
    short_tail->set_effects(short_settings);
    long_tail->set_effects(long_settings);
    (void)short_tail->chord_on(1);
    (void)long_tail->chord_on(1);
    short_tail->render(buffer.data(), frames);
    long_tail->render(buffer.data(), frames);
    (void)short_tail->chord_off(1);
    (void)long_tail->chord_off(1);
    constexpr std::size_t tail_frames = 24000;
    std::vector<float> short_tail_output(tail_frames * 2, 0.0f);
    std::vector<float> long_tail_output(tail_frames * 2, 0.0f);
    short_tail->render(short_tail_output.data(), tail_frames);
    long_tail->render(long_tail_output.data(), tail_frames);
    check(rms(long_tail_output, 36000, 12000) > rms(short_tail_output, 36000, 12000) * 1.5f,
        "reverb Decay controls the audible late-tail duration");

    chord_lover::SynthEngine rack(48000.0);
    chord_lover::EffectsSettings rack_effects;
    rack_effects.drive = 0.5f;
    rack_effects.compressor = 0.45f;
    rack_effects.compressor_threshold_db = -22.0f;
    rack_effects.compressor_ratio = 5.0f;
    rack_effects.compressor_attack_seconds = 0.008f;
    rack_effects.compressor_release_seconds = 0.35f;
    rack_effects.compressor_knee_db = 8.0f;
    rack_effects.compressor_makeup_db = 2.0f;
    rack_effects.eq_low_db = 2.0f;
    rack_effects.eq_mid_db = -1.5f;
    rack_effects.eq_high_db = 3.0f;
    rack_effects.eq_low_hz = 300.0f;
    rack_effects.eq_mid_hz = 2400.0f;
    rack_effects.eq_high_hz = 12000.0f;
    rack_effects.bitcrusher = 0.22f;
    rack_effects.phaser_mix = 0.35f;
    rack_effects.phaser_depth = 0.8f;
    rack_effects.phaser_center_hz = 1200.0f;
    rack_effects.phaser_feedback = -0.2f;
    rack_effects.flanger_mix = 0.25f;
    rack_effects.flanger_depth = 0.7f;
    rack_effects.flanger_delay_ms = 3.2f;
    rack_effects.flanger_feedback = 0.35f;
    rack_effects.tape_wobble = 0.3f;
    rack_effects.stereo_width = 1.4f;
    rack.set_effects(rack_effects);
    check(std::abs(rack.patch().effects.compressor_release_seconds - 0.35f) < 0.0001f &&
        std::abs(rack.patch().effects.compressor_ratio - 5.0f) < 0.0001f &&
        std::abs(rack.patch().effects.compressor_threshold_db + 22.0f) < 0.0001f,
        "the compressor exposes threshold, ratio, attack, release, knee, and makeup controls");
    (void)rack.chord_on(1);
    rack.render(buffer.data(), frames);
    check(std::all_of(buffer.begin(), buffer.end(), [](float sample) {
        return std::isfinite(sample) && std::abs(sample) <= 1.0f;
    }), "the compact effects rack remains finite and limiter-bounded");

    chord_lover::SynthEngine uncompressed(48000.0);
    chord_lover::SynthEngine compressed(48000.0);
    chord_lover::EffectsSettings strong_compression;
    strong_compression.compressor = 1.0f;
    strong_compression.compressor_threshold_db = -36.0f;
    strong_compression.compressor_ratio = 12.0f;
    strong_compression.compressor_attack_seconds = 0.0005f;
    strong_compression.compressor_release_seconds = 0.2f;
    strong_compression.compressor_knee_db = 6.0f;
    compressed.set_effects(strong_compression);
    std::array<float, frames * 2> uncompressed_buffer{};
    std::array<float, frames * 2> compressed_buffer{};
    (void)uncompressed.chord_on(1);
    (void)compressed.chord_on(1);
    uncompressed.render(uncompressed_buffer.data(), frames);
    compressed.render(compressed_buffer.data(), frames);
    check(rms(compressed_buffer, 2400, 7200) < rms(uncompressed_buffer, 2400, 7200) * 0.8f,
        "the compressor's threshold, ratio, and attack produce measurable gain reduction");

    chord_lover::SynthEngine low_eq_left(48000.0);
    chord_lover::SynthEngine low_eq_right(48000.0);
    chord_lover::EffectsSettings left_eq;
    chord_lover::EffectsSettings right_eq;
    left_eq.eq_low_db = 10.0f;
    right_eq.eq_low_db = 10.0f;
    left_eq.eq_low_hz = 60.0f;
    right_eq.eq_low_hz = 800.0f;
    low_eq_left.set_effects(left_eq);
    low_eq_right.set_effects(right_eq);
    (void)low_eq_left.chord_on(1);
    (void)low_eq_right.chord_on(1);
    std::array<float, frames * 2> low_eq_left_buffer{};
    std::array<float, frames * 2> low_eq_right_buffer{};
    low_eq_left.render(low_eq_left_buffer.data(), frames);
    low_eq_right.render(low_eq_right_buffer.data(), frames);
    double moved_eq_difference = 0.0;
    for (std::size_t index = 0; index < low_eq_left_buffer.size(); ++index) {
        moved_eq_difference += std::abs(low_eq_left_buffer[index] - low_eq_right_buffer[index]);
    }
    check(moved_eq_difference / static_cast<double>(low_eq_left_buffer.size()) > 0.0001,
        "moving an EQ point horizontally changes the rendered spectrum");

    chord_lover::SynthEngine overload(48000.0);
    chord_lover::SynthPatch overload_patch;
    overload_patch.oscillator.waveform = chord_lover::Waveform::Saw;
    overload_patch.synth_level = 1.5f;
    overload_patch.effects.eq_low_db = 12.0f;
    overload_patch.effects.eq_mid_db = 12.0f;
    overload_patch.effects.eq_high_db = 12.0f;
    overload_patch.effects.chorus_mix = 1.0f;
    overload_patch.effects.delay_mix = 0.75f;
    overload_patch.effects.delay_seconds = 0.04f;
    overload_patch.effects.delay_feedback = 0.88f;
    overload_patch.effects.reverb_mix = 0.75f;
    overload_patch.effects.reverb_type = chord_lover::ReverbType::Ambient;
    overload_patch.effects.reverb_size = 1.0f;
    overload.set_patch(overload_patch);
    overload.set_master_gain(2.0f);
    overload.set_chord_note_count(12);
    (void)overload.chord_on(1);
    (void)overload.chord_on(3);
    (void)overload.chord_on(5);
    for (int block = 0; block < 20; ++block) {
        overload.render(buffer.data(), frames);
    }
    check(std::all_of(buffer.begin(), buffer.end(), [](float sample) {
        return std::isfinite(sample) && std::abs(sample) <= 0.90001f;
    }), "extreme gain and feedback remain finite with output headroom");
    check(std::none_of(buffer.begin(), buffer.end(), [](float sample) {
        return std::abs(sample) == 0.90f;
    }), "overload protection does not produce a flat hard-clipped ceiling");
}

void recording_tests() {
    constexpr std::size_t frames = 4800;
    std::array<float, frames * 2> buffer{};
    chord_lover::SynthEngine synth(48000.0);
    const auto path = std::filesystem::temp_directory_path() / "chord-lover-core-test.wav";
    std::filesystem::remove(path);

    check(synth.start_recording(path.string()), "WAV recorder starts");
    check(synth.chord_on(1), "recorded chord event accepted");
    synth.render(buffer.data(), frames);
    check(synth.stop_recording(), "WAV recorder stops and finalizes");
    check(synth.recorded_frame_count() == frames, "WAV recorder captures every rendered frame");
    check(synth.recording_dropped_frame_count() == 0, "WAV recorder drops no frames");

    std::ifstream file(path, std::ios::binary);
    std::array<char, 12> header{};
    file.read(header.data(), static_cast<std::streamsize>(header.size()));
    check(std::string(header.data(), 4) == "RIFF", "recording has a RIFF header");
    check(std::string(header.data() + 8, 4) == "WAVE", "recording has a WAVE signature");
    file.seekg(0, std::ios::end);
    check(file.tellg() == static_cast<std::streamoff>(44 + (frames * 4)), "recording has expected PCM size");
    file.close();
    std::filesystem::remove(path);

    const auto metronome_path = std::filesystem::temp_directory_path() / "chord-lover-metronome-test.wav";
    std::filesystem::remove(metronome_path);
    chord_lover::SynthEngine metronome(48000.0);
    metronome.set_bpm(120.0f);
    metronome.set_metronome_enabled(true);
    buffer.fill(0.0f);
    check(metronome.start_recording(metronome_path.string()), "metronome exclusion recording starts");
    metronome.render(buffer.data(), frames);
    check(metronome.stop_recording(), "metronome exclusion recording finalizes");
    check(std::any_of(buffer.begin(), buffer.end(), [](float sample) { return std::abs(sample) > 0.001f; }),
        "metronome is audible in monitor output");

    std::ifstream metronome_file(metronome_path, std::ios::binary);
    metronome_file.seekg(44, std::ios::beg);
    std::vector<std::int16_t> pcm(frames * 2);
    metronome_file.read(reinterpret_cast<char*>(pcm.data()),
        static_cast<std::streamsize>(pcm.size() * sizeof(std::int16_t)));
    check(std::all_of(pcm.begin(), pcm.end(), [](std::int16_t sample) { return sample == 0; }),
        "monitor metronome is excluded from exported WAV samples");
    metronome_file.close();
    std::filesystem::remove(metronome_path);
}

void sampler_tests() {
    constexpr std::uint32_t sample_rate = 48000;
    constexpr std::size_t frames = sample_rate / 2;
    const auto path = std::filesystem::temp_directory_path() / "chord-lover-sampler-test.wav";
    std::filesystem::remove(path);
    auto writer = std::make_unique<chord_lover::WavRecorder>();
    check(writer->start(path.string(), sample_rate), "sampler fixture writer starts");
    std::vector<float> source(frames * 2);
    for (std::size_t frame = 0; frame < frames; ++frame) {
        const float value = 0.7f * static_cast<float>(
            std::sin((2.0 * 3.14159265358979323846 * 440.0 * frame) / sample_rate));
        source[frame * 2] = value;
        source[(frame * 2) + 1] = value;
    }
    writer->push_interleaved(source.data(), frames);
    check(writer->stop(), "sampler fixture writer stops");

    chord_lover::SynthEngine sampler(sample_rate);
    std::string error;
    check(sampler.load_sample_layer(0, path.string(), error), "native sampler loads a PCM WAV");
    check(sampler.sample_layer_duration(0) > 0.45f, "native sampler exposes sample duration");
    check(sampler.sample_layer_waveform(0, 64).size() == 64, "native sampler creates a waveform preview");
    check(std::abs(sampler.detect_sample_root_note(0) - 69) <= 1, "automatic root detection recognizes A4");
    auto patch = sampler.patch();
    patch.synth_level = 0.0f;
    patch.sample_layers[0].enabled = true;
    patch.sample_layers[0].root_note = 60;
    patch.sample_layers[0].gain = 0.8f;
    sampler.set_patch(patch);
    check(sampler.chord_on(1), "sample-backed chord starts");
    std::array<float, 4096> output{};
    sampler.render(output.data(), output.size() / 2);
    check(rms(output) > 0.005f, "sample layer renders without the oscillator layer");
    check(std::all_of(output.begin(), output.end(), [](float value) { return std::isfinite(value); }),
        "sample layer remains finite");
    std::filesystem::remove(path);
}

} // namespace

int main() {
    harmony_tests();
    synth_tests();
    sound_design_tests();
    recording_tests();
    sampler_tests();

    if (failures == 0) {
        std::cout << "All chord_lover core tests passed.\n";
        return EXIT_SUCCESS;
    }
    std::cerr << failures << " test(s) failed.\n";
    return EXIT_FAILURE;
}
