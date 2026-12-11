#pragma once

#include "chord_lover/harmony.hpp"
#include "chord_lover/sample_data.hpp"
#include "chord_lover/wav_recorder.hpp"

#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

namespace chord_lover {

enum class Waveform : std::uint8_t {
    Sine,
    Saw,
    Triangle,
    Square,
};

enum class InstrumentModel : std::uint8_t {
    Generic,
    PluckedString,
    HammeredString,
    Flute,
    Brass,
    Reed,
    Mallet,
    ElectricPiano,
    Tonewheel,
    Harp,
};

enum class FilterMode : std::uint8_t {
    LowPass,
    HighPass,
    BandPass,
};

enum class ReverbType : std::uint8_t {
    Room,
    Hall,
    Ambient,
};

enum class LfoWaveform : std::uint8_t {
    Sine,
    Triangle,
    Square,
    Saw,
    Random,
};

enum class LfoDestination : std::uint8_t {
    Pitch,
    Filter,
    Amplitude,
    Timbre,
};

enum class SampleLoopMode : std::uint8_t {
    Off,
    Forward,
    PingPong,
};

struct SampleLayerSettings {
    bool enabled = false;
    std::uint8_t root_note = 60;
    float gain = 0.75f;
    float tune_semitones = 0.0f;
    float start_fraction = 0.0f;
    float end_fraction = 1.0f;
    SampleLoopMode loop_mode = SampleLoopMode::Off;
    bool reverse = false;
    bool follow_pitch = true;
    bool velocity_sensitive = true;
    float attack_seconds = 0.002f;
    float decay_seconds = 0.12f;
    float sustain_level = 1.0f;
    float release_seconds = 0.25f;
};

struct EnvelopeSettings {
    float attack_seconds = 0.008f;
    float decay_seconds = 0.12f;
    float sustain_level = 0.78f;
    float release_seconds = 0.18f;
};

struct OscillatorSettings {
    Waveform waveform = Waveform::Sine;
    float harmonic_mix = 0.0f;
    float noise_mix = 0.0f;
    float drift_cents = 0.0f;
    float glide_seconds = 0.045f;
    bool phase_reset = true;
    InstrumentModel instrument_model = InstrumentModel::Generic;
};

struct FilterSettings {
    FilterMode mode = FilterMode::LowPass;
    float cutoff_hz = 18000.0f;
    float resonance = 0.05f;
    float envelope_amount = 0.0f;
};

struct LfoSettings {
    float rate_hz = 5.0f;
    float pitch_depth_semitones = 0.0f;
    float filter_depth_octaves = 0.0f;
    LfoWaveform waveform = LfoWaveform::Sine;
    LfoDestination destination = LfoDestination::Pitch;
    float amount = 0.0f;
    bool retrigger = true;
};

struct EffectsSettings {
    float drive = 0.0f;
    float compressor = 0.0f;
    float compressor_threshold_db = -18.0f;
    float compressor_ratio = 4.0f;
    float compressor_attack_seconds = 0.01f;
    float compressor_release_seconds = 0.09f;
    float compressor_knee_db = 6.0f;
    float compressor_makeup_db = 0.0f;
    float eq_low_db = 0.0f;
    float eq_mid_db = 0.0f;
    float eq_high_db = 0.0f;
    float eq_low_hz = 120.0f;
    float eq_mid_hz = 1100.0f;
    float eq_high_hz = 9000.0f;
    float bitcrusher = 0.0f;
    float phaser_mix = 0.0f;
    float phaser_rate_hz = 0.35f;
    float phaser_depth = 0.75f;
    float phaser_center_hz = 800.0f;
    float phaser_feedback = 0.0f;
    float flanger_mix = 0.0f;
    float flanger_rate_hz = 0.25f;
    float flanger_depth = 0.7f;
    float flanger_delay_ms = 2.5f;
    float flanger_feedback = 0.25f;
    float tape_wobble = 0.0f;
    float stereo_width = 1.0f;
    float chorus_mix = 0.0f;
    float chorus_rate_hz = 0.8f;
    float chorus_depth_ms = 4.0f;
    float tremolo_depth = 0.0f;
    float tremolo_rate_hz = 5.0f;
    float delay_mix = 0.0f;
    float delay_seconds = 0.28f;
    float delay_feedback = 0.25f;
    float reverb_mix = 0.0f;
    ReverbType reverb_type = ReverbType::Room;
    float reverb_size = 0.5f;
    float reverb_damping = 0.45f;
    float reverb_decay_ms = 1800.0f;
    float reverb_pre_delay_ms = 18.0f;
    float reverb_low_cut_hz = 80.0f;
    float reverb_high_cut_hz = 12000.0f;
    float reverb_tone = 0.5f;
    float reverb_gain_db = 0.0f;
    bool reverb_late_reflections = true;
};

struct SynthPatch {
    OscillatorSettings oscillator{};
    EnvelopeSettings envelope{};
    EnvelopeSettings filter_envelope{};
    FilterSettings filter{};
    LfoSettings lfo{};
    LfoSettings lfo2{};
    EffectsSettings effects{};
    float synth_level = 1.0f;
    std::array<SampleLayerSettings, 2> sample_layers{};
};

class SynthEngine {
public:
    static constexpr std::size_t max_voices = 64;
    static constexpr std::size_t default_voice_count = 32;

    explicit SynthEngine(double sample_rate = 48000.0);
    ~SynthEngine();

    void set_sample_rate(double sample_rate) noexcept;
    void set_master_gain(float gain) noexcept;
    void set_envelope(EnvelopeSettings settings) noexcept;
    void set_waveform(Waveform waveform) noexcept;
    void set_oscillator(OscillatorSettings settings) noexcept;
    void set_instrument_model(InstrumentModel model) noexcept;
    void set_filter(FilterSettings settings) noexcept;
    void set_filter_envelope(EnvelopeSettings settings) noexcept;
    void set_lfo(LfoSettings settings) noexcept;
    void set_lfo2(LfoSettings settings) noexcept;
    void set_effects(EffectsSettings settings) noexcept;
    void set_patch(SynthPatch patch) noexcept;
    [[nodiscard]] SynthPatch patch() const noexcept;
    [[nodiscard]] bool load_sample_layer(std::size_t layer, const std::string& path, std::string& error);
    void clear_sample_layer(std::size_t layer) noexcept;
    [[nodiscard]] std::string sample_layer_name(std::size_t layer) const;
    [[nodiscard]] float sample_layer_duration(std::size_t layer) const noexcept;
    [[nodiscard]] std::vector<float> sample_layer_waveform(std::size_t layer, std::size_t points) const;
    [[nodiscard]] int detect_sample_root_note(std::size_t layer) const noexcept;
    void set_voice_leading(bool enabled) noexcept;
    [[nodiscard]] bool is_voice_leading() const noexcept;
    void set_chord_note_count(std::size_t note_count) noexcept;
    [[nodiscard]] std::size_t chord_note_count() const noexcept;
    void set_chord_humanize_ms(float milliseconds) noexcept;
    [[nodiscard]] float chord_humanize_ms() const noexcept;
    void set_max_voice_count(std::size_t voice_count) noexcept;
    [[nodiscard]] std::size_t max_voice_count() const noexcept;
    [[nodiscard]] std::size_t sounding_voice_count() const noexcept;
    void set_bpm(float bpm) noexcept;
    [[nodiscard]] float bpm() const noexcept;
    void set_metronome_enabled(bool enabled) noexcept;
    [[nodiscard]] bool is_metronome_enabled() const noexcept;

    void set_tonic_pitch_class(std::uint8_t pitch_class) noexcept;
    void set_scale_family(ScaleFamily family) noexcept;
    void set_octave(int octave) noexcept;

    [[nodiscard]] Chord chord_for_degree(
        std::uint8_t degree,
        ChordColor color = ChordColor::Base,
        std::int8_t inversion = 0) const;
    [[nodiscard]] Chord strum_chord_for_degree(
        std::uint8_t degree,
        ChordColor color,
        std::int8_t inversion,
        std::size_t string_count,
        float tone_offset) const;

    [[nodiscard]] bool chord_on(
        std::uint8_t degree,
        ChordColor color = ChordColor::Base,
        float velocity = 0.85f,
        std::int8_t inversion = 0) noexcept;
    [[nodiscard]] bool chord_morph(
        std::uint8_t degree,
        ChordColor color,
        float velocity = 0.85f,
        std::int8_t inversion = 0) noexcept;
    [[nodiscard]] bool chord_strum_note(
        std::uint8_t degree,
        std::size_t note_index,
        ChordColor color = ChordColor::Base,
        float velocity = 0.85f,
        std::int8_t inversion = 0,
        std::size_t string_count = 0,
        float tone_offset = 0.5f,
        bool polyphonic = false,
        bool waterfall = false) noexcept;
    [[nodiscard]] std::size_t active_strum_note_count(std::uint8_t degree) const noexcept;
    [[nodiscard]] bool chord_off(std::uint8_t degree) noexcept;
    [[nodiscard]] bool all_notes_off() noexcept;

    // Interleaved stereo output. This method performs no allocation or locking.
    void render(float* output, std::size_t frame_count) noexcept;

    [[nodiscard]] bool start_recording(const std::string& path);
    [[nodiscard]] bool stop_recording() noexcept;
    [[nodiscard]] bool is_recording() const noexcept;
    [[nodiscard]] std::uint64_t recorded_frame_count() const noexcept;
    [[nodiscard]] std::uint64_t recording_dropped_frame_count() const noexcept;

    [[nodiscard]] std::uint64_t dropped_event_count() const noexcept;

private:
    enum class EventType : std::uint8_t {
        NoteOn,
        RetriggerNote,
        LegatoNoteOn,
        NoteMorph,
        NoteOff,
        StrumDamp,
        WaterfallDamp,
        StopNote,
        AllNotesOff,
        MasterGain,
        Patch,
        MaxVoices,
        Tempo,
        MetronomeEnable,
        SampleLayer,
    };

    struct Event {
        EventType type = EventType::AllNotesOff;
        std::uint8_t note = 0;
        std::uint8_t target_note = 0;
        float value = 0.0f;
        std::uint32_t delay_samples = 0;
        SynthPatch patch{};
        std::uint8_t layer = 0;
        std::shared_ptr<const SampleData> sample_data;
    };

    template <std::size_t Capacity>
    class EventQueue {
    public:
        bool push(const Event& event) noexcept {
            const auto write = write_index_.load(std::memory_order_relaxed);
            const auto next = (write + 1) % Capacity;
            if (next == read_index_.load(std::memory_order_acquire)) {
                return false;
            }
            events_[write] = event;
            write_index_.store(next, std::memory_order_release);
            return true;
        }

        bool pop(Event& event) noexcept {
            const auto read = read_index_.load(std::memory_order_relaxed);
            if (read == write_index_.load(std::memory_order_acquire)) {
                return false;
            }
            event = events_[read];
            read_index_.store((read + 1) % Capacity, std::memory_order_release);
            return true;
        }

    private:
        std::array<Event, Capacity> events_{};
        std::atomic<std::size_t> write_index_{0};
        std::atomic<std::size_t> read_index_{0};
    };

    enum class EnvelopeStage : std::uint8_t {
        Idle,
        Attack,
        Decay,
        Sustain,
        Release,
    };

    struct Voice {
        // A fixed-size, fractionally read delay line models a vibrating string.
        // 2048 samples reaches below the app's playable range at 48 kHz while
        // keeping all storage fixed and allocation-free on the audio thread.
        static constexpr std::size_t string_buffer_capacity = 2048;
        std::uint8_t note = 0;
        float velocity = 0.0f;
        double phase = 0.0;
        double phase_increment = 0.0;
        double base_frequency = 440.0;
        double target_frequency = 440.0;
        double frequency_step = 0.0;
        std::uint32_t glide_samples_remaining = 0;
        double lfo_phase = 0.0;
        double lfo2_phase = 0.0;
        float lfo_random = 0.0f;
        float lfo2_random = 0.0f;
        float drift_ratio = 1.0f;
        float envelope_level = 0.0f;
        float release_step = 0.0f;
        float filter_envelope_level = 0.0f;
        float filter_release_step = 0.0f;
        float filter_ic1 = 0.0f;
        float filter_ic2 = 0.0f;
        float morph_gain = 1.0f;
        float morph_gain_step = 0.0f;
        std::uint32_t noise_state = 1;
        std::uint8_t hold_count = 0;
        std::uint64_t age = 0;
        std::uint64_t samples_since_start = 0;
        std::uint32_t start_delay_samples = 0;
        std::size_t string_write_index = 0;
        float string_previous = 0.0f;
        float body_mode_1_y1 = 0.0f;
        float body_mode_1_y2 = 0.0f;
        float body_mode_2_y1 = 0.0f;
        float body_mode_2_y2 = 0.0f;
        float body_mode_3_y1 = 0.0f;
        float body_mode_3_y2 = 0.0f;
        float model_noise_smooth = 0.0f;
        float model_noise_slow = 0.0f;
        float last_output = 0.0f;
        float retrigger_tail = 0.0f;
        std::uint32_t retrigger_tail_samples = 0;
        std::uint32_t retrigger_tail_total = 1;
        std::array<double, 2> sample_position{};
        std::array<bool, 2> sample_forward{{true, true}};
        std::array<bool, 2> sample_active{};
        std::array<float, 2> sample_envelope_level{};
        std::array<float, 2> sample_release_step{};
        std::array<EnvelopeStage, 2> sample_stage{{EnvelopeStage::Idle, EnvelopeStage::Idle}};
        EnvelopeStage stage = EnvelopeStage::Idle;
        EnvelopeStage filter_stage = EnvelopeStage::Idle;
    };

    struct PadState {
        Chord chord{};
        std::array<bool, Chord::max_notes> note_active{};
        bool active = false;
    };

    bool enqueue(const Event& event) noexcept;
    void consume_events() noexcept;
    void start_note(std::uint8_t note, float velocity, std::uint32_t delay_samples = 0) noexcept;
    void retrigger_note(std::uint8_t note, float velocity, std::uint32_t delay_samples = 0) noexcept;
    void start_note_legato(std::uint8_t note, float velocity) noexcept;
    void morph_note(std::uint8_t source_note, std::uint8_t target_note, float velocity) noexcept;
    void release_note(std::uint8_t note) noexcept;
    void damp_strum_note(std::uint8_t note) noexcept;
    void damp_waterfall_note(std::uint8_t note) noexcept;
    void stop_note_immediately(std::uint8_t note) noexcept;
    Voice& voice_for_note(std::uint8_t note) noexcept;
    void begin_retrigger_tail(Voice& voice) noexcept;
    float apply_retrigger_tail(Voice& voice, float output) noexcept;
    float render_voice(Voice& voice) noexcept;
    void initialize_plucked_string(Voice& voice, bool settled) noexcept;
    float* string_buffer_for(Voice& voice) noexcept;
    void initialize_sample_playback(Voice& voice) noexcept;
    float render_sample_layers(Voice& voice) noexcept;
    float next_sample_envelope(Voice& voice, std::size_t layer) noexcept;
    float next_envelope(Voice& voice) noexcept;
    float next_filter_envelope(Voice& voice) noexcept;
    float process_voice_filter(Voice& voice, float input, float cutoff_hz) noexcept;
    void process_effects(float input, float& left, float& right) noexcept;
    static double midi_note_frequency(std::uint8_t note) noexcept;
    static float poly_blep(float phase, float phase_increment) noexcept;

    Harmony harmony_{};
    std::array<PadState, 7> pads_{};
    bool voice_leading_ = false;
    std::atomic<std::size_t> requested_chord_note_count_{3};
    std::atomic<float> requested_chord_humanize_ms_{0.0f};
    std::uint32_t chord_humanize_random_state_ = 0x6D2B79F5u;
    std::unique_ptr<EventQueue<256>> events_;
    std::array<Voice, max_voices> voices_{};
    std::unique_ptr<std::array<float, max_voices * Voice::string_buffer_capacity>> string_buffers_;
    std::size_t max_voice_count_ = default_voice_count;
    std::atomic<std::size_t> requested_max_voice_count_{default_voice_count};
    std::atomic<float> requested_bpm_{120.0f};
    std::atomic<bool> requested_metronome_enabled_{false};

    double sample_rate_ = 48000.0;
    float master_gain_ = 0.25f;
    float voice_mix_gain_ = 1.0f;
    float voice_mix_smoothing_coefficient_ = 0.0025f;
    bool voices_were_silent_ = true;
    float limiter_gain_ = 1.0f;
    float limiter_attack_coefficient_ = 0.02f;
    float limiter_release_coefficient_ = 0.0002f;
    float bpm_ = 120.0f;
    bool metronome_enabled_ = false;
    double metronome_samples_until_beat_ = 0.0;
    double metronome_phase_ = 0.0;
    double metronome_frequency_ = 1200.0;
    float metronome_envelope_ = 0.0f;
    std::uint8_t metronome_beat_index_ = 0;
    SynthPatch control_patch_{};
    SynthPatch patch_{};
    std::array<std::shared_ptr<const SampleData>, 2> control_sample_layers_{};
    std::array<std::shared_ptr<const SampleData>, 2> sample_layers_{};
    std::array<double, 2> global_lfo_phase_{};
    std::array<float, 2> global_lfo_random_{};
    std::uint32_t global_lfo_random_state_ = 0xA341316Cu;
    std::uint64_t voice_age_ = 0;
    std::atomic<std::uint64_t> dropped_events_{0};
    std::unique_ptr<WavRecorder> recorder_;
    struct EffectsState;
    std::unique_ptr<EffectsState> effects_;
};

} // namespace chord_lover
