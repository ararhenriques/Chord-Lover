#include "chord_synth_stream.hpp"

#ifdef __ANDROID__
#include "android_audio_driver.hpp"
#endif

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/classes/project_settings.hpp>

#include <algorithm>

namespace chord_lover::godot_adapter {

void ChordSynthPlayback::_bind_methods() {
}

void ChordSynthPlayback::set_engine(std::shared_ptr<SynthEngine> engine) noexcept {
    engine_ = std::move(engine);
}

void ChordSynthPlayback::_start(double from_position) {
    playback_position_ = std::max(0.0, from_position);
    playing_ = true;
}

void ChordSynthPlayback::_stop() {
    playing_ = false;
    if (engine_) {
        (void)engine_->all_notes_off();
    }
}

bool ChordSynthPlayback::_is_playing() const {
    return playing_;
}

int32_t ChordSynthPlayback::_get_loop_count() const {
    return 0;
}

double ChordSynthPlayback::_get_playback_position() const {
    return playback_position_;
}

void ChordSynthPlayback::_seek(double position) {
    playback_position_ = std::max(0.0, position);
}

int32_t ChordSynthPlayback::_mix(godot::AudioFrame* buffer, float rate_scale, int32_t frames) {
    (void)rate_scale;
    if (!playing_ || !engine_ || buffer == nullptr || frames <= 0) {
        return 0;
    }

    static_assert(sizeof(godot::AudioFrame) == sizeof(float) * 2, "AudioFrame must be interleaved stereo floats");
    engine_->render(reinterpret_cast<float*>(buffer), static_cast<std::size_t>(frames));
    playback_position_ += static_cast<double>(frames) / 48000.0;
    return frames;
}

ChordSynthStream::ChordSynthStream() : engine_(std::make_shared<SynthEngine>(sample_rate_)) {
}

ChordSynthStream::~ChordSynthStream() {
    stop_native_audio();
    (void)engine_->stop_recording();
}

godot::Ref<godot::AudioStreamPlayback> ChordSynthStream::_instantiate_playback() const {
    godot::Ref<ChordSynthPlayback> playback;
    playback.instantiate();
    playback->set_engine(engine_);
    return playback;
}

godot::String ChordSynthStream::_get_stream_name() const {
    return "Chord Lover Synth";
}

double ChordSynthStream::_get_length() const {
    return 0.0;
}

bool ChordSynthStream::_is_monophonic() const {
    return false;
}

void ChordSynthStream::set_sample_rate(double sample_rate) noexcept {
    sample_rate_ = std::clamp(sample_rate, 8000.0, 192000.0);
    engine_->set_sample_rate(sample_rate_);
}

double ChordSynthStream::get_sample_rate() const noexcept {
    return sample_rate_;
}

void ChordSynthStream::set_tonic(int tonic) noexcept {
    tonic_ = ((tonic % 12) + 12) % 12;
    engine_->set_tonic_pitch_class(static_cast<std::uint8_t>(tonic_));
}

int ChordSynthStream::get_tonic() const noexcept {
    return tonic_;
}

void ChordSynthStream::set_minor(bool minor) noexcept {
    minor_ = minor;
    engine_->set_scale_family(minor ? ScaleFamily::NaturalMinor : ScaleFamily::Major);
}

bool ChordSynthStream::is_minor() const noexcept {
    return minor_;
}

void ChordSynthStream::set_octave(int octave) noexcept {
    octave_ = std::clamp(octave, -1, 8);
    engine_->set_octave(octave_);
}

int ChordSynthStream::get_octave() const noexcept {
    return octave_;
}

void ChordSynthStream::set_master_gain(float gain) noexcept {
    engine_->set_master_gain(gain);
}

void ChordSynthStream::set_waveform(int waveform) noexcept {
    engine_->set_waveform(waveform_from_int(waveform));
}

void ChordSynthStream::set_oscillator(int waveform, float harmonic_mix, float noise_mix) noexcept {
    engine_->set_oscillator({waveform_from_int(waveform), harmonic_mix, noise_mix});
}

void ChordSynthStream::set_oscillator_extended(
    int waveform,
    float harmonic_mix,
    float noise_mix,
    float drift_cents,
    float glide_seconds,
    bool phase_reset) noexcept {
    engine_->set_oscillator({
        waveform_from_int(waveform),
        harmonic_mix,
        noise_mix,
        drift_cents,
        glide_seconds,
        phase_reset,
    });
}

void ChordSynthStream::set_instrument_model(int model) noexcept {
    engine_->set_instrument_model(instrument_model_from_int(model));
}

void ChordSynthStream::set_envelope(float attack, float decay, float sustain, float release) noexcept {
    engine_->set_envelope({attack, decay, sustain, release});
}

void ChordSynthStream::set_filter_envelope(float attack, float decay, float sustain, float release) noexcept {
    engine_->set_filter_envelope({attack, decay, sustain, release});
}

void ChordSynthStream::set_filter(int mode, float cutoff_hz, float resonance, float envelope_amount) noexcept {
    engine_->set_filter({filter_mode_from_int(mode), cutoff_hz, resonance, envelope_amount});
}

void ChordSynthStream::set_lfo(float rate_hz, float pitch_depth, float filter_depth) noexcept {
    engine_->set_lfo({rate_hz, pitch_depth, filter_depth});
}

void ChordSynthStream::set_mod_lfo(
    int index,
    int waveform,
    float rate_hz,
    int destination,
    float amount,
    bool retrigger) noexcept {
    LfoSettings settings;
    settings.rate_hz = rate_hz;
    settings.waveform = lfo_waveform_from_int(waveform);
    settings.destination = lfo_destination_from_int(destination);
    settings.amount = amount;
    settings.retrigger = retrigger;
    if (index == 1) {
        engine_->set_lfo2(settings);
    } else {
        engine_->set_lfo(settings);
    }
}

void ChordSynthStream::set_chorus(float mix, float rate, float depth) noexcept {
    auto effects = engine_->patch().effects;
    effects.chorus_mix = mix;
    effects.chorus_rate_hz = rate;
    effects.chorus_depth_ms = depth;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_tremolo(float depth, float rate) noexcept {
    auto effects = engine_->patch().effects;
    effects.tremolo_depth = depth;
    effects.tremolo_rate_hz = rate;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_delay(float mix, float time, float feedback) noexcept {
    auto effects = engine_->patch().effects;
    effects.delay_mix = mix;
    effects.delay_seconds = time;
    effects.delay_feedback = feedback;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_reverb(int type, float mix, float size, float damping) noexcept {
    auto effects = engine_->patch().effects;
    effects.reverb_type = reverb_type_from_int(type);
    effects.reverb_mix = mix;
    effects.reverb_size = size;
    effects.reverb_damping = damping;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_reverb_extended(
    int type,
    float mix,
    float size,
    float damping,
    float decay_ms,
    float pre_delay_ms,
    float low_cut_hz,
    float high_cut_hz,
    float tone,
    float gain_db,
    bool late_reflections) noexcept {
    auto effects = engine_->patch().effects;
    effects.reverb_type = reverb_type_from_int(type);
    effects.reverb_mix = mix;
    effects.reverb_size = size;
    effects.reverb_damping = damping;
    effects.reverb_decay_ms = decay_ms;
    effects.reverb_pre_delay_ms = pre_delay_ms;
    effects.reverb_low_cut_hz = low_cut_hz;
    effects.reverb_high_cut_hz = high_cut_hz;
    effects.reverb_tone = tone;
    effects.reverb_gain_db = gain_db;
    effects.reverb_late_reflections = late_reflections;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_compressor(float mix, float threshold_db, float ratio,
    float attack_seconds, float release_seconds, float knee_db, float makeup_db) noexcept {
    auto effects = engine_->patch().effects;
    effects.compressor = mix;
    effects.compressor_threshold_db = threshold_db;
    effects.compressor_ratio = ratio;
    effects.compressor_attack_seconds = attack_seconds;
    effects.compressor_release_seconds = release_seconds;
    effects.compressor_knee_db = knee_db;
    effects.compressor_makeup_db = makeup_db;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_compressor_release(float seconds) noexcept {
    auto effects = engine_->patch().effects;
    effects.compressor_release_seconds = seconds;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_phaser(float mix, float rate, float depth,
    float center_hz, float feedback) noexcept {
    auto effects = engine_->patch().effects;
    effects.phaser_mix = mix;
    effects.phaser_rate_hz = rate;
    effects.phaser_depth = depth;
    effects.phaser_center_hz = center_hz;
    effects.phaser_feedback = feedback;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_flanger(float mix, float rate, float depth,
    float delay_ms, float feedback) noexcept {
    auto effects = engine_->patch().effects;
    effects.flanger_mix = mix;
    effects.flanger_rate_hz = rate;
    effects.flanger_depth = depth;
    effects.flanger_delay_ms = delay_ms;
    effects.flanger_feedback = feedback;
    engine_->set_effects(effects);
}

void ChordSynthStream::set_extra_effects(
    float drive, float compressor, float eq_low_db, float eq_mid_db, float eq_high_db,
    float eq_low_hz, float eq_mid_hz, float eq_high_hz,
    float bitcrusher, float phaser_mix, float phaser_rate, float flanger_mix,
    float flanger_rate, float tape_wobble, float stereo_width) noexcept {
    auto effects = engine_->patch().effects;
    effects.drive = drive;
    effects.compressor = compressor;
    effects.eq_low_db = eq_low_db;
    effects.eq_mid_db = eq_mid_db;
    effects.eq_high_db = eq_high_db;
    effects.eq_low_hz = eq_low_hz;
    effects.eq_mid_hz = eq_mid_hz;
    effects.eq_high_hz = eq_high_hz;
    effects.bitcrusher = bitcrusher;
    effects.phaser_mix = phaser_mix;
    effects.phaser_rate_hz = phaser_rate;
    effects.flanger_mix = flanger_mix;
    effects.flanger_rate_hz = flanger_rate;
    effects.tape_wobble = tape_wobble;
    effects.stereo_width = stereo_width;
    engine_->set_effects(effects);
}

bool ChordSynthStream::load_sample_layer(int layer, const godot::String& path) {
    const auto safe_layer = static_cast<std::size_t>(std::clamp(layer, 0, 1));
    const auto absolute = godot::ProjectSettings::get_singleton()->globalize_path(path);
    const godot::CharString utf8 = absolute.utf8();
    std::string error;
    const bool loaded = engine_->load_sample_layer(safe_layer, utf8.get_data(), error);
    sample_error_ = error.c_str();
    return loaded;
}

void ChordSynthStream::clear_sample_layer(int layer) noexcept {
    engine_->clear_sample_layer(static_cast<std::size_t>(std::clamp(layer, 0, 1)));
    sample_error_ = "";
}

void ChordSynthStream::set_sample_layer_settings(
    int layer, bool enabled, int root_note, float gain, float tune_semitones,
    float start_fraction, float end_fraction, int loop_mode, bool reverse,
    bool follow_pitch, bool velocity_sensitive, float attack, float decay,
    float sustain, float release, float synth_level) noexcept {
    auto patch = engine_->patch();
    const auto index = static_cast<std::size_t>(std::clamp(layer, 0, 1));
    auto& settings = patch.sample_layers[index];
    settings.enabled = enabled;
    settings.root_note = static_cast<std::uint8_t>(std::clamp(root_note, 0, 127));
    settings.gain = gain;
    settings.tune_semitones = tune_semitones;
    settings.start_fraction = start_fraction;
    settings.end_fraction = end_fraction;
    settings.loop_mode = static_cast<SampleLoopMode>(std::clamp(loop_mode, 0, 2));
    settings.reverse = reverse;
    settings.follow_pitch = follow_pitch;
    settings.velocity_sensitive = velocity_sensitive;
    settings.attack_seconds = attack;
    settings.decay_seconds = decay;
    settings.sustain_level = sustain;
    settings.release_seconds = release;
    patch.synth_level = synth_level;
    engine_->set_patch(patch);
}

godot::String ChordSynthStream::sample_layer_name(int layer) const {
    return engine_->sample_layer_name(static_cast<std::size_t>(std::clamp(layer, 0, 1))).c_str();
}

float ChordSynthStream::sample_layer_duration(int layer) const noexcept {
    return engine_->sample_layer_duration(static_cast<std::size_t>(std::clamp(layer, 0, 1)));
}

godot::PackedFloat32Array ChordSynthStream::sample_layer_waveform(int layer, int points) const {
    godot::PackedFloat32Array packed;
    const auto values = engine_->sample_layer_waveform(
        static_cast<std::size_t>(std::clamp(layer, 0, 1)),
        static_cast<std::size_t>(std::clamp(points, 8, 512)));
    packed.resize(static_cast<int64_t>(values.size()));
    for (std::size_t index = 0; index < values.size(); ++index) {
        packed.set(static_cast<int64_t>(index), values[index]);
    }
    return packed;
}

int ChordSynthStream::detect_sample_root_note(int layer) const noexcept {
    return engine_->detect_sample_root_note(static_cast<std::size_t>(std::clamp(layer, 0, 1)));
}

godot::String ChordSynthStream::sample_error() const {
    return sample_error_;
}

void ChordSynthStream::set_voice_leading(bool enabled) noexcept {
    engine_->set_voice_leading(enabled);
}

bool ChordSynthStream::is_voice_leading() const noexcept {
    return engine_->is_voice_leading();
}

void ChordSynthStream::set_chord_note_count(int note_count) noexcept {
    engine_->set_chord_note_count(static_cast<std::size_t>(std::max(3, note_count)));
}

int ChordSynthStream::get_chord_note_count() const noexcept {
    return static_cast<int>(engine_->chord_note_count());
}

void ChordSynthStream::set_chord_humanize_ms(float milliseconds) noexcept {
    engine_->set_chord_humanize_ms(milliseconds);
}

float ChordSynthStream::get_chord_humanize_ms() const noexcept {
    return engine_->chord_humanize_ms();
}

void ChordSynthStream::set_max_voices(int voice_count) noexcept {
    engine_->set_max_voice_count(static_cast<std::size_t>(std::max(1, voice_count)));
}

int ChordSynthStream::get_max_voices() const noexcept {
    return static_cast<int>(engine_->max_voice_count());
}

void ChordSynthStream::set_bpm(float bpm) noexcept {
    engine_->set_bpm(bpm);
}

float ChordSynthStream::get_bpm() const noexcept {
    return engine_->bpm();
}

void ChordSynthStream::set_metronome_enabled(bool enabled) noexcept {
    engine_->set_metronome_enabled(enabled);
}

bool ChordSynthStream::is_metronome_enabled() const noexcept {
    return engine_->is_metronome_enabled();
}

bool ChordSynthStream::chord_on(int degree, int color, float velocity, int inversion) noexcept {
    return engine_->chord_on(
        static_cast<std::uint8_t>(degree),
        color_from_int(color),
        velocity,
        static_cast<std::int8_t>(std::clamp(inversion, -2, 2)));
}

bool ChordSynthStream::chord_morph(int degree, int color, float velocity, int inversion) noexcept {
    return engine_->chord_morph(
        static_cast<std::uint8_t>(degree),
        color_from_int(color),
        velocity,
        static_cast<std::int8_t>(std::clamp(inversion, -2, 2)));
}

bool ChordSynthStream::chord_strum_note(
    int degree,
    int note_index,
    int color,
    float velocity,
    int inversion,
    int string_count,
    float tone_offset,
    bool polyphonic,
    bool waterfall) noexcept {
    if (note_index < 0) {
        return false;
    }
    return engine_->chord_strum_note(
        static_cast<std::uint8_t>(degree),
        static_cast<std::size_t>(note_index),
        color_from_int(color),
        velocity,
        static_cast<std::int8_t>(std::clamp(inversion, -2, 2)),
        static_cast<std::size_t>(std::max(0, string_count)),
        tone_offset,
        polyphonic,
        waterfall);
}

bool ChordSynthStream::chord_off(int degree) noexcept {
    return engine_->chord_off(static_cast<std::uint8_t>(degree));
}

bool ChordSynthStream::all_notes_off() noexcept {
    return engine_->all_notes_off();
}

bool ChordSynthStream::start_recording(const godot::String& path) {
    const auto absolute_path = godot::ProjectSettings::get_singleton()->globalize_path(path);
    const godot::CharString utf8_path = absolute_path.utf8();
    return engine_->start_recording(utf8_path.get_data());
}

bool ChordSynthStream::stop_recording() noexcept {
    return engine_->stop_recording();
}

bool ChordSynthStream::is_recording() const noexcept {
    return engine_->is_recording();
}

int64_t ChordSynthStream::recorded_frame_count() const noexcept {
    return static_cast<int64_t>(engine_->recorded_frame_count());
}

int64_t ChordSynthStream::recording_dropped_frame_count() const noexcept {
    return static_cast<int64_t>(engine_->recording_dropped_frame_count());
}

bool ChordSynthStream::start_native_audio() noexcept {
#ifdef __ANDROID__
    if (!android_audio_) {
        android_audio_ = std::make_unique<AndroidAudioDriver>(engine_);
    }
    const bool started = android_audio_->start();
    if (started) {
        sample_rate_ = android_audio_->sample_rate();
    }
    return started;
#else
    return false;
#endif
}

bool ChordSynthStream::set_native_buffer_bursts(int burst_count) noexcept {
#ifdef __ANDROID__
    if (!android_audio_) {
        android_audio_ = std::make_unique<AndroidAudioDriver>(engine_);
    }
    return android_audio_->set_buffer_burst_count(burst_count);
#else
    (void)burst_count;
    return false;
#endif
}

void ChordSynthStream::stop_native_audio() noexcept {
#ifdef __ANDROID__
    if (android_audio_) {
        android_audio_->stop();
    }
#endif
}

bool ChordSynthStream::is_native_audio_running() const noexcept {
#ifdef __ANDROID__
    return android_audio_ && android_audio_->is_running();
#else
    return false;
#endif
}

int ChordSynthStream::native_sample_rate() const noexcept {
#ifdef __ANDROID__
    return android_audio_ ? android_audio_->sample_rate() : 0;
#else
    return 0;
#endif
}

int ChordSynthStream::native_frames_per_burst() const noexcept {
#ifdef __ANDROID__
    return android_audio_ ? android_audio_->frames_per_burst() : 0;
#else
    return 0;
#endif
}

int ChordSynthStream::native_buffer_size_frames() const noexcept {
#ifdef __ANDROID__
    return android_audio_ ? android_audio_->buffer_size_frames() : 0;
#else
    return 0;
#endif
}

int ChordSynthStream::native_buffer_bursts() const noexcept {
#ifdef __ANDROID__
    if (!android_audio_) {
        return 0;
    }
    const int frames_per_burst = android_audio_->frames_per_burst();
    if (frames_per_burst <= 0) {
        return android_audio_->preferred_buffer_burst_count();
    }
    return std::max(1, (android_audio_->buffer_size_frames() + frames_per_burst - 1) /
        frames_per_burst);
#else
    return 0;
#endif
}

int ChordSynthStream::native_xrun_count() const noexcept {
#ifdef __ANDROID__
    return android_audio_ ? android_audio_->xrun_count() : 0;
#else
    return 0;
#endif
}

godot::String ChordSynthStream::chord_name(int degree, int color, int inversion) const {
    try {
        const auto chord = engine_->chord_for_degree(
            static_cast<std::uint8_t>(degree),
            color_from_int(color),
            static_cast<std::int8_t>(std::clamp(inversion, -2, 2)));
        return chord.name.c_str();
    } catch (...) {
        return "";
    }
}

godot::PackedInt32Array ChordSynthStream::chord_notes(int degree, int color, int inversion) const {
    godot::PackedInt32Array notes;
    try {
        const auto chord = engine_->chord_for_degree(
            static_cast<std::uint8_t>(degree),
            color_from_int(color),
            static_cast<std::int8_t>(std::clamp(inversion, -2, 2)));
        notes.resize(static_cast<int64_t>(chord.note_count));
        for (std::size_t i = 0; i < chord.note_count; ++i) {
            notes.set(static_cast<int64_t>(i), chord.midi_notes[i]);
        }
    } catch (...) {
    }
    return notes;
}

godot::PackedInt32Array ChordSynthStream::strum_chord_notes(
    int degree, int color, int inversion, int string_count, float tone_offset) const {
    godot::PackedInt32Array notes;
    const auto chord = engine_->strum_chord_for_degree(
        static_cast<std::uint8_t>(std::clamp(degree, 1, 7)),
        color_from_int(color),
        static_cast<std::int8_t>(std::clamp(inversion, -2, 2)),
        static_cast<std::size_t>(std::clamp(string_count, 1, 12)),
        std::clamp(tone_offset, 0.0f, 1.0f));
    notes.resize(static_cast<int64_t>(chord.note_count));
    for (std::size_t index = 0; index < chord.note_count; ++index) {
        notes.set(static_cast<int64_t>(index), static_cast<int32_t>(chord.midi_notes[index]));
    }
    return notes;
}

void ChordSynthStream::_bind_methods() {
    using namespace godot;

    ClassDB::bind_method(D_METHOD("set_sample_rate", "sample_rate"), &ChordSynthStream::set_sample_rate);
    ClassDB::bind_method(D_METHOD("get_sample_rate"), &ChordSynthStream::get_sample_rate);
    ClassDB::bind_method(D_METHOD("set_tonic", "tonic"), &ChordSynthStream::set_tonic);
    ClassDB::bind_method(D_METHOD("get_tonic"), &ChordSynthStream::get_tonic);
    ClassDB::bind_method(D_METHOD("set_minor", "minor"), &ChordSynthStream::set_minor);
    ClassDB::bind_method(D_METHOD("is_minor"), &ChordSynthStream::is_minor);
    ClassDB::bind_method(D_METHOD("set_octave", "octave"), &ChordSynthStream::set_octave);
    ClassDB::bind_method(D_METHOD("get_octave"), &ChordSynthStream::get_octave);
    ClassDB::bind_method(D_METHOD("set_master_gain", "gain"), &ChordSynthStream::set_master_gain);
    ClassDB::bind_method(D_METHOD("set_waveform", "waveform"), &ChordSynthStream::set_waveform);
    ClassDB::bind_method(
        D_METHOD("set_oscillator", "waveform", "harmonic_mix", "noise_mix"),
        &ChordSynthStream::set_oscillator);
    ClassDB::bind_method(
        D_METHOD(
            "set_oscillator_extended",
            "waveform",
            "harmonic_mix",
            "noise_mix",
            "drift_cents",
            "glide_seconds",
            "phase_reset"),
        &ChordSynthStream::set_oscillator_extended);
    ClassDB::bind_method(D_METHOD("set_instrument_model", "model"), &ChordSynthStream::set_instrument_model);
    ClassDB::bind_method(
        D_METHOD("set_envelope", "attack", "decay", "sustain", "release"),
        &ChordSynthStream::set_envelope);
    ClassDB::bind_method(
        D_METHOD("set_filter_envelope", "attack", "decay", "sustain", "release"),
        &ChordSynthStream::set_filter_envelope);
    ClassDB::bind_method(
        D_METHOD("set_filter", "mode", "cutoff_hz", "resonance", "envelope_amount"),
        &ChordSynthStream::set_filter);
    ClassDB::bind_method(
        D_METHOD("set_lfo", "rate_hz", "pitch_depth", "filter_depth"),
        &ChordSynthStream::set_lfo);
    ClassDB::bind_method(
        D_METHOD("set_mod_lfo", "index", "waveform", "rate_hz", "destination", "amount", "retrigger"),
        &ChordSynthStream::set_mod_lfo);
    ClassDB::bind_method(D_METHOD("set_chorus", "mix", "rate", "depth"), &ChordSynthStream::set_chorus);
    ClassDB::bind_method(D_METHOD("set_tremolo", "depth", "rate"), &ChordSynthStream::set_tremolo);
    ClassDB::bind_method(D_METHOD("set_delay", "mix", "time", "feedback"), &ChordSynthStream::set_delay);
    ClassDB::bind_method(D_METHOD("set_reverb", "type", "mix", "size", "damping"), &ChordSynthStream::set_reverb);
    ClassDB::bind_method(
        D_METHOD("set_reverb_extended", "type", "mix", "size", "damping", "decay_ms",
            "pre_delay_ms", "low_cut_hz", "high_cut_hz", "tone", "gain_db", "late_reflections"),
        &ChordSynthStream::set_reverb_extended);
    ClassDB::bind_method(
        D_METHOD("set_compressor", "mix", "threshold_db", "ratio", "attack_seconds",
            "release_seconds", "knee_db", "makeup_db"),
        &ChordSynthStream::set_compressor);
    ClassDB::bind_method(D_METHOD("set_compressor_release", "seconds"), &ChordSynthStream::set_compressor_release);
    ClassDB::bind_method(
        D_METHOD("set_phaser", "mix", "rate", "depth", "center_hz", "feedback"),
        &ChordSynthStream::set_phaser);
    ClassDB::bind_method(
        D_METHOD("set_flanger", "mix", "rate", "depth", "delay_ms", "feedback"),
        &ChordSynthStream::set_flanger);
    ClassDB::bind_method(
        D_METHOD("set_extra_effects", "drive", "compressor", "eq_low_db", "eq_mid_db", "eq_high_db",
            "eq_low_hz", "eq_mid_hz", "eq_high_hz",
            "bitcrusher", "phaser_mix", "phaser_rate", "flanger_mix", "flanger_rate",
            "tape_wobble", "stereo_width"),
        &ChordSynthStream::set_extra_effects);
    ClassDB::bind_method(D_METHOD("load_sample_layer", "layer", "path"), &ChordSynthStream::load_sample_layer);
    ClassDB::bind_method(D_METHOD("clear_sample_layer", "layer"), &ChordSynthStream::clear_sample_layer);
    ClassDB::bind_method(
        D_METHOD("set_sample_layer_settings", "layer", "enabled", "root_note", "gain", "tune_semitones",
            "start_fraction", "end_fraction", "loop_mode", "reverse", "follow_pitch",
            "velocity_sensitive", "attack", "decay", "sustain", "release", "synth_level"),
        &ChordSynthStream::set_sample_layer_settings);
    ClassDB::bind_method(D_METHOD("sample_layer_name", "layer"), &ChordSynthStream::sample_layer_name);
    ClassDB::bind_method(D_METHOD("sample_layer_duration", "layer"), &ChordSynthStream::sample_layer_duration);
    ClassDB::bind_method(D_METHOD("sample_layer_waveform", "layer", "points"),
        &ChordSynthStream::sample_layer_waveform, DEFVAL(128));
    ClassDB::bind_method(D_METHOD("detect_sample_root_note", "layer"),
        &ChordSynthStream::detect_sample_root_note);
    ClassDB::bind_method(D_METHOD("sample_error"), &ChordSynthStream::sample_error);
    ClassDB::bind_method(D_METHOD("set_voice_leading", "enabled"), &ChordSynthStream::set_voice_leading);
    ClassDB::bind_method(D_METHOD("is_voice_leading"), &ChordSynthStream::is_voice_leading);
    ClassDB::bind_method(D_METHOD("set_chord_note_count", "note_count"), &ChordSynthStream::set_chord_note_count);
    ClassDB::bind_method(D_METHOD("get_chord_note_count"), &ChordSynthStream::get_chord_note_count);
    ClassDB::bind_method(D_METHOD("set_chord_humanize_ms", "milliseconds"), &ChordSynthStream::set_chord_humanize_ms);
    ClassDB::bind_method(D_METHOD("get_chord_humanize_ms"), &ChordSynthStream::get_chord_humanize_ms);
    ClassDB::bind_method(D_METHOD("set_max_voices", "voice_count"), &ChordSynthStream::set_max_voices);
    ClassDB::bind_method(D_METHOD("get_max_voices"), &ChordSynthStream::get_max_voices);
    ClassDB::bind_method(D_METHOD("set_bpm", "bpm"), &ChordSynthStream::set_bpm);
    ClassDB::bind_method(D_METHOD("get_bpm"), &ChordSynthStream::get_bpm);
    ClassDB::bind_method(D_METHOD("set_metronome_enabled", "enabled"), &ChordSynthStream::set_metronome_enabled);
    ClassDB::bind_method(D_METHOD("is_metronome_enabled"), &ChordSynthStream::is_metronome_enabled);
    ClassDB::bind_method(
        D_METHOD("chord_on", "degree", "color", "velocity", "inversion"),
        &ChordSynthStream::chord_on,
        DEFVAL(0),
        DEFVAL(0.85f),
        DEFVAL(0));
    ClassDB::bind_method(
        D_METHOD("chord_morph", "degree", "color", "velocity", "inversion"),
        &ChordSynthStream::chord_morph,
        DEFVAL(0),
        DEFVAL(0.85f),
        DEFVAL(0));
    ClassDB::bind_method(
        D_METHOD("chord_strum_note", "degree", "note_index", "color", "velocity", "inversion", "string_count", "tone_offset", "polyphonic", "waterfall"),
        &ChordSynthStream::chord_strum_note,
        DEFVAL(0),
        DEFVAL(0.85f),
        DEFVAL(0),
        DEFVAL(0),
        DEFVAL(0.5f),
        DEFVAL(false),
        DEFVAL(false));
    ClassDB::bind_method(D_METHOD("chord_off", "degree"), &ChordSynthStream::chord_off);
    ClassDB::bind_method(D_METHOD("all_notes_off"), &ChordSynthStream::all_notes_off);
    ClassDB::bind_method(D_METHOD("start_recording", "path"), &ChordSynthStream::start_recording);
    ClassDB::bind_method(D_METHOD("stop_recording"), &ChordSynthStream::stop_recording);
    ClassDB::bind_method(D_METHOD("is_recording"), &ChordSynthStream::is_recording);
    ClassDB::bind_method(D_METHOD("recorded_frame_count"), &ChordSynthStream::recorded_frame_count);
    ClassDB::bind_method(
        D_METHOD("recording_dropped_frame_count"),
        &ChordSynthStream::recording_dropped_frame_count);
    ClassDB::bind_method(D_METHOD("start_native_audio"), &ChordSynthStream::start_native_audio);
    ClassDB::bind_method(
        D_METHOD("set_native_buffer_bursts", "burst_count"),
        &ChordSynthStream::set_native_buffer_bursts);
    ClassDB::bind_method(D_METHOD("stop_native_audio"), &ChordSynthStream::stop_native_audio);
    ClassDB::bind_method(D_METHOD("is_native_audio_running"), &ChordSynthStream::is_native_audio_running);
    ClassDB::bind_method(D_METHOD("native_sample_rate"), &ChordSynthStream::native_sample_rate);
    ClassDB::bind_method(D_METHOD("native_frames_per_burst"), &ChordSynthStream::native_frames_per_burst);
    ClassDB::bind_method(D_METHOD("native_buffer_size_frames"), &ChordSynthStream::native_buffer_size_frames);
    ClassDB::bind_method(D_METHOD("native_buffer_bursts"), &ChordSynthStream::native_buffer_bursts);
    ClassDB::bind_method(D_METHOD("native_xrun_count"), &ChordSynthStream::native_xrun_count);
    ClassDB::bind_method(
        D_METHOD("chord_name", "degree", "color", "inversion"),
        &ChordSynthStream::chord_name,
        DEFVAL(0),
        DEFVAL(0));
    ClassDB::bind_method(
        D_METHOD("chord_notes", "degree", "color", "inversion"),
        &ChordSynthStream::chord_notes,
        DEFVAL(0),
        DEFVAL(0));
    ClassDB::bind_method(
        D_METHOD("strum_chord_notes", "degree", "color", "inversion", "string_count", "tone_offset"),
        &ChordSynthStream::strum_chord_notes,
        DEFVAL(0),
        DEFVAL(0),
        DEFVAL(6),
        DEFVAL(0.5f));

    ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "sample_rate", PROPERTY_HINT_RANGE, "8000,192000,1"), "set_sample_rate", "get_sample_rate");
    ADD_PROPERTY(PropertyInfo(Variant::INT, "tonic", PROPERTY_HINT_RANGE, "0,11,1"), "set_tonic", "get_tonic");
    ADD_PROPERTY(PropertyInfo(Variant::BOOL, "minor"), "set_minor", "is_minor");
    ADD_PROPERTY(PropertyInfo(Variant::INT, "octave", PROPERTY_HINT_RANGE, "-1,8,1"), "set_octave", "get_octave");
}

ChordColor ChordSynthStream::color_from_int(int color) noexcept {
    return static_cast<ChordColor>(std::clamp(color, 0, 24));
}

Waveform ChordSynthStream::waveform_from_int(int waveform) noexcept {
    return static_cast<Waveform>(std::clamp(waveform, 0, 3));
}

InstrumentModel ChordSynthStream::instrument_model_from_int(int model) noexcept {
    return static_cast<InstrumentModel>(std::clamp(model, 0, 9));
}

LfoWaveform ChordSynthStream::lfo_waveform_from_int(int waveform) noexcept {
    return static_cast<LfoWaveform>(std::clamp(waveform, 0, 4));
}

LfoDestination ChordSynthStream::lfo_destination_from_int(int destination) noexcept {
    return static_cast<LfoDestination>(std::clamp(destination, 0, 3));
}

FilterMode ChordSynthStream::filter_mode_from_int(int mode) noexcept {
    return static_cast<FilterMode>(std::clamp(mode, 0, 2));
}

ReverbType ChordSynthStream::reverb_type_from_int(int type) noexcept {
    return static_cast<ReverbType>(std::clamp(type, 0, 2));
}

} // namespace chord_lover::godot_adapter
