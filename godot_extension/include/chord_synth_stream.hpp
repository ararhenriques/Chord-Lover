#pragma once

#include "chord_lover/synth_engine.hpp"

#include <godot_cpp/classes/audio_stream.hpp>
#include <godot_cpp/classes/audio_stream_playback.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>

#include <memory>

namespace chord_lover::godot_adapter {

#ifdef __ANDROID__
class AndroidAudioDriver;
#endif

class ChordSynthPlayback final : public godot::AudioStreamPlayback {
    GDCLASS(ChordSynthPlayback, godot::AudioStreamPlayback)

public:
    void set_engine(std::shared_ptr<SynthEngine> engine) noexcept;

    void _start(double from_position) override;
    void _stop() override;
    bool _is_playing() const override;
    int32_t _get_loop_count() const override;
    double _get_playback_position() const override;
    void _seek(double position) override;
    int32_t _mix(godot::AudioFrame* buffer, float rate_scale, int32_t frames) override;

protected:
    static void _bind_methods();

private:
    std::shared_ptr<SynthEngine> engine_;
    bool playing_ = false;
    double playback_position_ = 0.0;
};

class ChordSynthStream final : public godot::AudioStream {
    GDCLASS(ChordSynthStream, godot::AudioStream)

public:
    ChordSynthStream();
    ~ChordSynthStream();

    godot::Ref<godot::AudioStreamPlayback> _instantiate_playback() const override;
    godot::String _get_stream_name() const override;
    double _get_length() const override;
    bool _is_monophonic() const override;

    void set_sample_rate(double sample_rate) noexcept;
    double get_sample_rate() const noexcept;
    void set_tonic(int tonic) noexcept;
    int get_tonic() const noexcept;
    void set_minor(bool minor) noexcept;
    bool is_minor() const noexcept;
    void set_octave(int octave) noexcept;
    int get_octave() const noexcept;
    void set_master_gain(float gain) noexcept;
    void set_waveform(int waveform) noexcept;
    void set_oscillator(int waveform, float harmonic_mix, float noise_mix) noexcept;
    void set_oscillator_extended(
        int waveform,
        float harmonic_mix,
        float noise_mix,
        float drift_cents,
        float glide_seconds,
        bool phase_reset) noexcept;
    void set_instrument_model(int model) noexcept;
    void set_envelope(float attack, float decay, float sustain, float release) noexcept;
    void set_filter_envelope(float attack, float decay, float sustain, float release) noexcept;
    void set_filter(int mode, float cutoff_hz, float resonance, float envelope_amount) noexcept;
    void set_lfo(float rate_hz, float pitch_depth, float filter_depth) noexcept;
    void set_mod_lfo(
        int index,
        int waveform,
        float rate_hz,
        int destination,
        float amount,
        bool retrigger) noexcept;
    void set_chorus(float mix, float rate, float depth) noexcept;
    void set_tremolo(float depth, float rate) noexcept;
    void set_delay(float mix, float time, float feedback) noexcept;
    void set_reverb(int type, float mix, float size, float damping) noexcept;
    void set_reverb_extended(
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
        bool late_reflections) noexcept;
    void set_compressor(float mix, float threshold_db, float ratio, float attack_seconds,
        float release_seconds, float knee_db, float makeup_db) noexcept;
    void set_compressor_release(float seconds) noexcept;
    void set_phaser(float mix, float rate, float depth, float center_hz, float feedback) noexcept;
    void set_flanger(float mix, float rate, float depth, float delay_ms, float feedback) noexcept;
    void set_extra_effects(
        float drive, float compressor, float eq_low_db, float eq_mid_db, float eq_high_db,
        float eq_low_hz, float eq_mid_hz, float eq_high_hz,
        float bitcrusher, float phaser_mix, float phaser_rate, float flanger_mix,
        float flanger_rate, float tape_wobble, float stereo_width) noexcept;
    bool load_sample_layer(int layer, const godot::String& path);
    void clear_sample_layer(int layer) noexcept;
    void set_sample_layer_settings(
        int layer, bool enabled, int root_note, float gain, float tune_semitones,
        float start_fraction, float end_fraction, int loop_mode, bool reverse,
        bool follow_pitch, bool velocity_sensitive, float attack, float decay,
        float sustain, float release, float synth_level) noexcept;
    godot::String sample_layer_name(int layer) const;
    float sample_layer_duration(int layer) const noexcept;
    godot::PackedFloat32Array sample_layer_waveform(int layer, int points = 128) const;
    int detect_sample_root_note(int layer) const noexcept;
    godot::String sample_error() const;
    void set_voice_leading(bool enabled) noexcept;
    bool is_voice_leading() const noexcept;
    void set_chord_note_count(int note_count) noexcept;
    int get_chord_note_count() const noexcept;
    void set_chord_humanize_ms(float milliseconds) noexcept;
    float get_chord_humanize_ms() const noexcept;
    void set_max_voices(int voice_count) noexcept;
    int get_max_voices() const noexcept;
    void set_bpm(float bpm) noexcept;
    float get_bpm() const noexcept;
    void set_metronome_enabled(bool enabled) noexcept;
    bool is_metronome_enabled() const noexcept;

    bool chord_on(int degree, int color = 0, float velocity = 0.85f, int inversion = 0) noexcept;
    bool chord_morph(int degree, int color = 0, float velocity = 0.85f, int inversion = 0) noexcept;
    bool chord_strum_note(
        int degree,
        int note_index,
        int color = 0,
        float velocity = 0.85f,
        int inversion = 0,
        int string_count = 0,
        float tone_offset = 0.5f,
        bool polyphonic = false,
        bool waterfall = false) noexcept;
    bool chord_off(int degree) noexcept;
    bool all_notes_off() noexcept;
    bool start_recording(const godot::String& path);
    bool stop_recording() noexcept;
    bool is_recording() const noexcept;
    int64_t recorded_frame_count() const noexcept;
    int64_t recording_dropped_frame_count() const noexcept;
    bool start_native_audio() noexcept;
    bool set_native_buffer_bursts(int burst_count) noexcept;
    void stop_native_audio() noexcept;
    bool is_native_audio_running() const noexcept;
    int native_sample_rate() const noexcept;
    int native_frames_per_burst() const noexcept;
    int native_buffer_size_frames() const noexcept;
    int native_buffer_bursts() const noexcept;
    int native_xrun_count() const noexcept;
    godot::String chord_name(int degree, int color = 0, int inversion = 0) const;
    godot::PackedInt32Array chord_notes(int degree, int color = 0, int inversion = 0) const;
    godot::PackedInt32Array strum_chord_notes(
        int degree,
        int color = 0,
        int inversion = 0,
        int string_count = 6,
        float tone_offset = 0.5f) const;

protected:
    static void _bind_methods();

private:
    static ChordColor color_from_int(int color) noexcept;
    static Waveform waveform_from_int(int waveform) noexcept;
    static InstrumentModel instrument_model_from_int(int model) noexcept;
    static LfoWaveform lfo_waveform_from_int(int waveform) noexcept;
    static LfoDestination lfo_destination_from_int(int destination) noexcept;
    static FilterMode filter_mode_from_int(int mode) noexcept;
    static ReverbType reverb_type_from_int(int type) noexcept;

    std::shared_ptr<SynthEngine> engine_;
    double sample_rate_ = 48000.0;
    int tonic_ = 0;
    bool minor_ = false;
    int octave_ = 4;
    godot::String sample_error_;
#ifdef __ANDROID__
    std::unique_ptr<AndroidAudioDriver> android_audio_;
#endif
};

} // namespace chord_lover::godot_adapter
