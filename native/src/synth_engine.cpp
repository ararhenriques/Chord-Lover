#include "chord_lover/synth_engine.hpp"

#include <algorithm>
#include <cmath>
#include <limits>
#include <utility>

namespace chord_lover {
namespace {

constexpr double pi = 3.14159265358979323846;
constexpr float output_limiter_threshold = 0.82f;
constexpr float output_ceiling = 0.90f;

float soft_limit_output(float sample) noexcept {
    const float magnitude = std::abs(sample);
    if (magnitude <= output_limiter_threshold) {
        return sample;
    }

    // Preserve the clean signal below the knee, then approach the ceiling
    // asymptotically. Unlike a hard clamp this cannot create a flat-topped
    // waveform when a loud transient reaches the output stage.
    constexpr float range = output_ceiling - output_limiter_threshold;
    const float normalized_excess = (magnitude - output_limiter_threshold) / range;
    const float shaped = output_limiter_threshold +
        (range * (normalized_excess / (1.0f + normalized_excess)));
    return std::copysign(std::min(shaped, output_ceiling), sample);
}

float bound_effect_feedback(float sample) noexcept {
    // Feedback reservoirs can otherwise grow far above full scale even though
    // their eventual output is limited. Saturating the stored signal keeps the
    // delay and reverb stable without abruptly clipping their audible tails.
    constexpr float reservoir_limit = 2.0f;
    return reservoir_limit * std::tanh(sample / reservoir_limit);
}

float lfo_sample(const LfoSettings& settings, double phase, float random_value) noexcept {
    const auto wrapped = phase - std::floor(phase);
    switch (settings.waveform) {
    case LfoWaveform::Sine:
        return static_cast<float>(std::sin(wrapped * 2.0 * pi));
    case LfoWaveform::Triangle:
        return 1.0f - (4.0f * std::abs(static_cast<float>(wrapped) - 0.5f));
    case LfoWaveform::Square:
        return wrapped < 0.5 ? 1.0f : -1.0f;
    case LfoWaveform::Saw:
        return static_cast<float>((2.0 * wrapped) - 1.0);
    case LfoWaveform::Random:
        return random_value;
    }
    return 0.0f;
}

void sanitize_envelope(EnvelopeSettings& envelope) noexcept {
    envelope.attack_seconds = std::clamp(envelope.attack_seconds, 0.001f, 10.0f);
    envelope.decay_seconds = std::clamp(envelope.decay_seconds, 0.001f, 10.0f);
    envelope.sustain_level = std::clamp(envelope.sustain_level, 0.0f, 1.0f);
    envelope.release_seconds = std::clamp(envelope.release_seconds, 0.001f, 20.0f);
}

void sanitize_lfo(LfoSettings& lfo) noexcept {
    lfo.rate_hz = std::clamp(lfo.rate_hz, 0.05f, 20.0f);
    lfo.pitch_depth_semitones = std::clamp(lfo.pitch_depth_semitones, 0.0f, 2.0f);
    lfo.filter_depth_octaves = std::clamp(lfo.filter_depth_octaves, 0.0f, 4.0f);
    lfo.waveform = static_cast<LfoWaveform>(std::clamp(static_cast<int>(lfo.waveform), 0, 4));
    lfo.destination = static_cast<LfoDestination>(std::clamp(static_cast<int>(lfo.destination), 0, 3));
    lfo.amount = std::clamp(lfo.amount, 0.0f, 1.0f);
}

SynthPatch sanitize_patch(SynthPatch patch) noexcept {
    patch.filter.mode = static_cast<FilterMode>(std::clamp(static_cast<int>(patch.filter.mode), 0, 2));
    patch.oscillator.harmonic_mix = std::clamp(patch.oscillator.harmonic_mix, 0.0f, 1.0f);
    patch.oscillator.noise_mix = std::clamp(patch.oscillator.noise_mix, 0.0f, 0.5f);
    patch.oscillator.drift_cents = std::clamp(patch.oscillator.drift_cents, 0.0f, 25.0f);
    patch.oscillator.glide_seconds = std::clamp(patch.oscillator.glide_seconds, 0.0f, 2.0f);
    patch.oscillator.instrument_model = static_cast<InstrumentModel>(
        std::clamp(static_cast<int>(patch.oscillator.instrument_model), 0, 9));
    sanitize_envelope(patch.envelope);
    sanitize_envelope(patch.filter_envelope);
    patch.filter.cutoff_hz = std::clamp(patch.filter.cutoff_hz, 40.0f, 20000.0f);
    patch.filter.resonance = std::clamp(patch.filter.resonance, 0.0f, 0.95f);
    patch.filter.envelope_amount = std::clamp(patch.filter.envelope_amount, -1.0f, 1.0f);
    sanitize_lfo(patch.lfo);
    sanitize_lfo(patch.lfo2);
    patch.effects.drive = std::clamp(patch.effects.drive, 0.0f, 1.0f);
    patch.effects.compressor = std::clamp(patch.effects.compressor, 0.0f, 1.0f);
    patch.effects.compressor_threshold_db = std::clamp(patch.effects.compressor_threshold_db, -60.0f, 0.0f);
    patch.effects.compressor_ratio = std::clamp(patch.effects.compressor_ratio, 1.0f, 20.0f);
    patch.effects.compressor_attack_seconds = std::clamp(
        patch.effects.compressor_attack_seconds, 0.0001f, 1.0f);
    patch.effects.compressor_release_seconds = std::clamp(
        patch.effects.compressor_release_seconds, 0.02f, 8.0f);
    patch.effects.compressor_knee_db = std::clamp(patch.effects.compressor_knee_db, 0.0f, 30.0f);
    patch.effects.compressor_makeup_db = std::clamp(patch.effects.compressor_makeup_db, 0.0f, 24.0f);
    patch.effects.eq_low_db = std::clamp(patch.effects.eq_low_db, -12.0f, 12.0f);
    patch.effects.eq_mid_db = std::clamp(patch.effects.eq_mid_db, -12.0f, 12.0f);
    patch.effects.eq_high_db = std::clamp(patch.effects.eq_high_db, -12.0f, 12.0f);
    patch.effects.eq_low_hz = std::clamp(patch.effects.eq_low_hz, 60.0f, 800.0f);
    patch.effects.eq_mid_hz = std::clamp(patch.effects.eq_mid_hz, 200.0f, 6000.0f);
    patch.effects.eq_high_hz = std::clamp(patch.effects.eq_high_hz, 2000.0f, 18000.0f);
    patch.effects.bitcrusher = std::clamp(patch.effects.bitcrusher, 0.0f, 1.0f);
    patch.effects.phaser_mix = std::clamp(patch.effects.phaser_mix, 0.0f, 1.0f);
    patch.effects.phaser_rate_hz = std::clamp(patch.effects.phaser_rate_hz, 0.05f, 5.0f);
    patch.effects.phaser_depth = std::clamp(patch.effects.phaser_depth, 0.0f, 1.0f);
    patch.effects.phaser_center_hz = std::clamp(patch.effects.phaser_center_hz, 40.0f, 12000.0f);
    patch.effects.phaser_feedback = std::clamp(patch.effects.phaser_feedback, -0.95f, 0.95f);
    patch.effects.flanger_mix = std::clamp(patch.effects.flanger_mix, 0.0f, 1.0f);
    patch.effects.flanger_rate_hz = std::clamp(patch.effects.flanger_rate_hz, 0.05f, 5.0f);
    patch.effects.flanger_depth = std::clamp(patch.effects.flanger_depth, 0.0f, 1.0f);
    patch.effects.flanger_delay_ms = std::clamp(patch.effects.flanger_delay_ms, 0.1f, 20.0f);
    patch.effects.flanger_feedback = std::clamp(patch.effects.flanger_feedback, -0.95f, 0.95f);
    patch.effects.tape_wobble = std::clamp(patch.effects.tape_wobble, 0.0f, 1.0f);
    patch.effects.stereo_width = std::clamp(patch.effects.stereo_width, 0.0f, 2.0f);
    patch.effects.chorus_mix = std::clamp(patch.effects.chorus_mix, 0.0f, 1.0f);
    patch.effects.chorus_rate_hz = std::clamp(patch.effects.chorus_rate_hz, 0.05f, 5.0f);
    patch.effects.chorus_depth_ms = std::clamp(patch.effects.chorus_depth_ms, 0.5f, 12.0f);
    patch.effects.tremolo_depth = std::clamp(patch.effects.tremolo_depth, 0.0f, 1.0f);
    patch.effects.tremolo_rate_hz = std::clamp(patch.effects.tremolo_rate_hz, 0.1f, 20.0f);
    patch.effects.delay_mix = std::clamp(patch.effects.delay_mix, 0.0f, 0.75f);
    patch.effects.delay_seconds = std::clamp(patch.effects.delay_seconds, 0.04f, 2.0f);
    patch.effects.delay_feedback = std::clamp(patch.effects.delay_feedback, 0.0f, 0.88f);
    patch.effects.reverb_mix = std::clamp(patch.effects.reverb_mix, 0.0f, 0.75f);
    patch.effects.reverb_type = static_cast<ReverbType>(
        std::clamp(static_cast<int>(patch.effects.reverb_type), 0, 2));
    patch.effects.reverb_size = std::clamp(patch.effects.reverb_size, 0.0f, 1.0f);
    patch.effects.reverb_damping = std::clamp(patch.effects.reverb_damping, 0.0f, 1.0f);
    patch.effects.reverb_decay_ms = std::clamp(patch.effects.reverb_decay_ms, 120.0f, 12000.0f);
    patch.effects.reverb_pre_delay_ms = std::clamp(patch.effects.reverb_pre_delay_ms, 0.0f, 250.0f);
    patch.effects.reverb_low_cut_hz = std::clamp(patch.effects.reverb_low_cut_hz, 20.0f, 1200.0f);
    patch.effects.reverb_high_cut_hz = std::clamp(patch.effects.reverb_high_cut_hz, 1200.0f, 20000.0f);
    patch.effects.reverb_tone = std::clamp(patch.effects.reverb_tone, 0.0f, 1.0f);
    patch.effects.reverb_gain_db = std::clamp(patch.effects.reverb_gain_db, -24.0f, 6.0f);
    patch.synth_level = std::clamp(patch.synth_level, 0.0f, 1.5f);
    for (auto& layer : patch.sample_layers) {
        layer.root_note = static_cast<std::uint8_t>(std::clamp<int>(layer.root_note, 0, 127));
        layer.gain = std::clamp(layer.gain, 0.0f, 1.5f);
        layer.tune_semitones = std::clamp(layer.tune_semitones, -24.0f, 24.0f);
        layer.start_fraction = std::clamp(layer.start_fraction, 0.0f, 0.995f);
        layer.end_fraction = std::clamp(layer.end_fraction, layer.start_fraction + 0.005f, 1.0f);
        layer.loop_mode = static_cast<SampleLoopMode>(
            std::clamp(static_cast<int>(layer.loop_mode), 0, 2));
        layer.attack_seconds = std::clamp(layer.attack_seconds, 0.001f, 10.0f);
        layer.decay_seconds = std::clamp(layer.decay_seconds, 0.001f, 10.0f);
        layer.sustain_level = std::clamp(layer.sustain_level, 0.0f, 1.0f);
        layer.release_seconds = std::clamp(layer.release_seconds, 0.001f, 20.0f);
    }
    return patch;
}

} // namespace

struct SynthEngine::EffectsState {
    static constexpr std::size_t chorus_capacity = 8192;
    static constexpr std::size_t delay_capacity = 131072;
    static constexpr std::size_t reverb_capacity = 8192;
    static constexpr std::size_t reverb_pre_delay_capacity = 65536;
    static constexpr std::size_t flanger_capacity = 4096;

    std::array<float, chorus_capacity> chorus{};
    std::array<float, delay_capacity> delay_left{};
    std::array<float, delay_capacity> delay_right{};
    std::array<std::array<float, reverb_capacity>, 4> reverb{};
    std::array<float, reverb_pre_delay_capacity> reverb_pre_delay{};
    std::array<float, flanger_capacity> flanger{};
    std::array<std::size_t, 4> reverb_index{};
    std::array<float, 4> reverb_damped{};
    std::size_t reverb_pre_delay_index = 0;
    float reverb_low_cut_state = 0.0f;
    float reverb_high_cut_state = 0.0f;
    float reverb_tone_low_left = 0.0f;
    float reverb_tone_low_right = 0.0f;
    std::size_t chorus_index = 0;
    std::size_t delay_index = 0;
    std::size_t flanger_index = 0;
    std::size_t crusher_counter = 0;
    float crusher_hold = 0.0f;
    float compressor_gain = 1.0f;
    struct Biquad {
        float b0 = 1.0f;
        float b1 = 0.0f;
        float b2 = 0.0f;
        float a1 = 0.0f;
        float a2 = 0.0f;
        float z1 = 0.0f;
        float z2 = 0.0f;

        void set(float nb0, float nb1, float nb2, float na0, float na1, float na2) noexcept {
            const float inverse_a0 = 1.0f / std::max(na0, 0.000001f);
            b0 = nb0 * inverse_a0;
            b1 = nb1 * inverse_a0;
            b2 = nb2 * inverse_a0;
            a1 = na1 * inverse_a0;
            a2 = na2 * inverse_a0;
        }

        float process(float input) noexcept {
            const float output = (b0 * input) + z1;
            z1 = (b1 * input) - (a1 * output) + z2;
            z2 = (b2 * input) - (a2 * output);
            return output;
        }
    };
    Biquad eq_low{};
    Biquad eq_mid{};
    Biquad eq_high{};
    float cached_eq_low_db = std::numeric_limits<float>::quiet_NaN();
    float cached_eq_mid_db = std::numeric_limits<float>::quiet_NaN();
    float cached_eq_high_db = std::numeric_limits<float>::quiet_NaN();
    float cached_eq_low_hz = std::numeric_limits<float>::quiet_NaN();
    float cached_eq_mid_hz = std::numeric_limits<float>::quiet_NaN();
    float cached_eq_high_hz = std::numeric_limits<float>::quiet_NaN();
    double cached_eq_sample_rate = 0.0;
    std::array<float, 6> phaser_x{};
    std::array<float, 6> phaser_y{};
    float phaser_feedback_sample = 0.0f;
    double chorus_phase = 0.0;
    double tremolo_phase = 0.0;
    double phaser_phase = 0.0;
    double flanger_phase = 0.0;
    double tape_phase = 0.0;
};

SynthEngine::SynthEngine(double sample_rate)
    : events_(std::make_unique<EventQueue<256>>()),
      string_buffers_(std::make_unique<std::array<float, max_voices * Voice::string_buffer_capacity>>()),
      recorder_(std::make_unique<WavRecorder>()), effects_(std::make_unique<EffectsState>()) {
    set_sample_rate(sample_rate);
}

SynthEngine::~SynthEngine() = default;

void SynthEngine::set_sample_rate(double sample_rate) noexcept {
    sample_rate_ = std::clamp(sample_rate, 8000.0, 192000.0);
    voice_mix_smoothing_coefficient_ = 1.0f - std::exp(
        -1.0f / static_cast<float>(0.008 * sample_rate_));
    limiter_attack_coefficient_ = 1.0f - std::exp(
        -1.0f / static_cast<float>(0.001 * sample_rate_));
    limiter_release_coefficient_ = 1.0f - std::exp(
        -1.0f / static_cast<float>(0.18 * sample_rate_));
}

void SynthEngine::set_master_gain(float gain) noexcept {
    Event event;
    event.type = EventType::MasterGain;
    event.value = std::clamp(gain, 0.0f, 2.0f);
    enqueue(event);
}

void SynthEngine::set_envelope(EnvelopeSettings settings) noexcept {
    auto next = control_patch_;
    next.envelope = settings;
    set_patch(next);
}

void SynthEngine::set_waveform(Waveform waveform) noexcept {
    auto next = control_patch_;
    next.oscillator.waveform = waveform;
    set_patch(next);
}

void SynthEngine::set_oscillator(OscillatorSettings settings) noexcept {
    auto next = control_patch_;
    next.oscillator = settings;
    set_patch(next);
}

void SynthEngine::set_instrument_model(InstrumentModel model) noexcept {
    auto next = control_patch_;
    next.oscillator.instrument_model = model;
    set_patch(next);
}

void SynthEngine::set_filter(FilterSettings settings) noexcept {
    auto next = control_patch_;
    next.filter = settings;
    set_patch(next);
}

void SynthEngine::set_filter_envelope(EnvelopeSettings settings) noexcept {
    auto next = control_patch_;
    next.filter_envelope = settings;
    set_patch(next);
}

void SynthEngine::set_lfo(LfoSettings settings) noexcept {
    auto next = control_patch_;
    next.lfo = settings;
    set_patch(next);
}

void SynthEngine::set_lfo2(LfoSettings settings) noexcept {
    auto next = control_patch_;
    next.lfo2 = settings;
    set_patch(next);
}

void SynthEngine::set_effects(EffectsSettings settings) noexcept {
    auto next = control_patch_;
    next.effects = settings;
    set_patch(next);
}

void SynthEngine::set_patch(SynthPatch patch) noexcept {
    control_patch_ = sanitize_patch(patch);
    Event event;
    event.type = EventType::Patch;
    event.patch = control_patch_;
    enqueue(event);
}

SynthPatch SynthEngine::patch() const noexcept {
    return control_patch_;
}

bool SynthEngine::load_sample_layer(std::size_t layer, const std::string& path, std::string& error) {
    if (layer >= control_sample_layers_.size()) {
        error = "Invalid sample layer.";
        return false;
    }
    auto result = load_wav_sample(path, 30.0f);
    if (!result.sample) {
        error = result.error;
        return false;
    }
    control_sample_layers_[layer] = result.sample;
    Event event;
    event.type = EventType::SampleLayer;
    event.layer = static_cast<std::uint8_t>(layer);
    event.sample_data = result.sample;
    if (!enqueue(event)) {
        error = "The audio command queue is busy. Try again.";
        return false;
    }
    error.clear();
    return true;
}

void SynthEngine::clear_sample_layer(std::size_t layer) noexcept {
    if (layer >= control_sample_layers_.size()) {
        return;
    }
    control_sample_layers_[layer].reset();
    Event event;
    event.type = EventType::SampleLayer;
    event.layer = static_cast<std::uint8_t>(layer);
    event.sample_data.reset();
    enqueue(event);
}

std::string SynthEngine::sample_layer_name(std::size_t layer) const {
    if (layer >= control_sample_layers_.size() || !control_sample_layers_[layer]) {
        return {};
    }
    return control_sample_layers_[layer]->display_name;
}

float SynthEngine::sample_layer_duration(std::size_t layer) const noexcept {
    if (layer >= control_sample_layers_.size() || !control_sample_layers_[layer]) {
        return 0.0f;
    }
    return control_sample_layers_[layer]->duration_seconds();
}

std::vector<float> SynthEngine::sample_layer_waveform(std::size_t layer, std::size_t points) const {
    std::vector<float> result;
    if (layer >= control_sample_layers_.size() || !control_sample_layers_[layer] || points == 0) {
        return result;
    }
    const auto& samples = control_sample_layers_[layer]->mono_samples;
    result.resize(std::min(points, samples.size()));
    for (std::size_t point = 0; point < result.size(); ++point) {
        const auto begin = (point * samples.size()) / result.size();
        const auto end = std::max(begin + 1, ((point + 1) * samples.size()) / result.size());
        float peak = 0.0f;
        for (auto index = begin; index < std::min(end, samples.size()); ++index) {
            if (std::abs(samples[index]) > std::abs(peak)) {
                peak = samples[index];
            }
        }
        result[point] = peak;
    }
    return result;
}

int SynthEngine::detect_sample_root_note(std::size_t layer) const noexcept {
    if (layer >= control_sample_layers_.size() || !control_sample_layers_[layer]) {
        return -1;
    }
    const auto& data = *control_sample_layers_[layer];
    if (data.mono_samples.size() < 512 || data.sample_rate == 0) {
        return -1;
    }
    const std::size_t decimation = std::max<std::size_t>(1, data.sample_rate / 12000u);
    const double analysis_rate = static_cast<double>(data.sample_rate) / decimation;
    const std::size_t window = std::min<std::size_t>(4096, data.mono_samples.size() / decimation);
    const std::size_t needed = window * decimation;
    const std::size_t start = std::min<std::size_t>(
        static_cast<std::size_t>(0.025 * data.sample_rate), data.mono_samples.size() - needed);
    const std::size_t minimum_lag = static_cast<std::size_t>(analysis_rate / 1600.0);
    const std::size_t maximum_lag = std::min<std::size_t>(
        static_cast<std::size_t>(analysis_rate / 45.0), window / 2);
    double best_score = 0.0;
    std::size_t best_lag = 0;
    std::vector<double> scores(maximum_lag + 1, 0.0);
    for (std::size_t lag = std::max<std::size_t>(2, minimum_lag); lag <= maximum_lag; ++lag) {
        double correlation = 0.0;
        double energy_a = 0.0;
        double energy_b = 0.0;
        for (std::size_t index = 0; index + lag < window; ++index) {
            const double a = data.mono_samples[start + (index * decimation)];
            const double b = data.mono_samples[start + ((index + lag) * decimation)];
            correlation += a * b;
            energy_a += a * a;
            energy_b += b * b;
        }
        const double score = correlation / std::sqrt(std::max(1.0e-12, energy_a * energy_b));
        scores[lag] = score;
        if (score > best_score) {
            best_score = score;
            best_lag = lag;
        }
    }
    const double peak_threshold = std::max(0.28, best_score * 0.90);
    for (std::size_t lag = std::max<std::size_t>(3, minimum_lag + 1); lag < maximum_lag; ++lag) {
        if (scores[lag] >= peak_threshold && scores[lag] >= scores[lag - 1] && scores[lag] >= scores[lag + 1]) {
            best_lag = lag;
            best_score = scores[lag];
            break;
        }
    }
    if (best_lag == 0 || best_score < 0.28) {
        return -1;
    }
    const double frequency = analysis_rate / best_lag;
    const int midi = static_cast<int>(std::lround(69.0 + (12.0 * std::log2(frequency / 440.0))));
    return std::clamp(midi, 0, 127);
}

void SynthEngine::set_voice_leading(bool enabled) noexcept {
    voice_leading_ = enabled;
}

bool SynthEngine::is_voice_leading() const noexcept {
    return voice_leading_;
}

void SynthEngine::set_chord_note_count(std::size_t note_count) noexcept {
    requested_chord_note_count_.store(
        std::clamp<std::size_t>(note_count, 3, Chord::max_notes),
        std::memory_order_relaxed);
}

std::size_t SynthEngine::chord_note_count() const noexcept {
    return requested_chord_note_count_.load(std::memory_order_relaxed);
}

void SynthEngine::set_chord_humanize_ms(float milliseconds) noexcept {
    requested_chord_humanize_ms_.store(
        std::clamp(milliseconds, 0.0f, 50.0f),
        std::memory_order_relaxed);
}

float SynthEngine::chord_humanize_ms() const noexcept {
    return requested_chord_humanize_ms_.load(std::memory_order_relaxed);
}

void SynthEngine::set_max_voice_count(std::size_t voice_count) noexcept {
    const auto safe_count = std::clamp<std::size_t>(voice_count, 1, max_voices);
    Event event;
    event.type = EventType::MaxVoices;
    event.value = static_cast<float>(safe_count);
    if (enqueue(event)) {
        requested_max_voice_count_.store(safe_count, std::memory_order_relaxed);
    }
}

std::size_t SynthEngine::max_voice_count() const noexcept {
    return requested_max_voice_count_.load(std::memory_order_relaxed);
}

std::size_t SynthEngine::sounding_voice_count() const noexcept {
    return static_cast<std::size_t>(std::count_if(voices_.begin(), voices_.end(), [](const Voice& voice) {
        return voice.stage != EnvelopeStage::Idle;
    }));
}

void SynthEngine::set_bpm(float bpm) noexcept {
    const float safe_bpm = std::clamp(bpm, 40.0f, 300.0f);
    Event event;
    event.type = EventType::Tempo;
    event.value = safe_bpm;
    if (enqueue(event)) {
        requested_bpm_.store(safe_bpm, std::memory_order_relaxed);
    }
}

float SynthEngine::bpm() const noexcept {
    return requested_bpm_.load(std::memory_order_relaxed);
}

void SynthEngine::set_metronome_enabled(bool enabled) noexcept {
    Event event;
    event.type = EventType::MetronomeEnable;
    event.value = enabled ? 1.0f : 0.0f;
    if (enqueue(event)) {
        requested_metronome_enabled_.store(enabled, std::memory_order_relaxed);
    }
}

bool SynthEngine::is_metronome_enabled() const noexcept {
    return requested_metronome_enabled_.load(std::memory_order_relaxed);
}

void SynthEngine::set_tonic_pitch_class(std::uint8_t pitch_class) noexcept {
    harmony_.set_tonic_pitch_class(pitch_class);
}

void SynthEngine::set_scale_family(ScaleFamily family) noexcept {
    harmony_.set_scale_family(family);
}

void SynthEngine::set_octave(int octave) noexcept {
    harmony_.set_octave(octave);
}

Chord SynthEngine::chord_for_degree(std::uint8_t degree, ChordColor color, std::int8_t inversion) const {
    // A manually selected inversion is an explicit voicing choice. Automatic
    // voice leading remains available for degrees left in root position.
    auto chord = voice_leading_ && inversion == 0
        ? harmony_.stable_voicing_for_degree(degree, color, inversion)
        : harmony_.chord_for_degree(degree, color, inversion);

    const auto natural_note_count = chord.note_count;
    const auto target_note_count = std::max(natural_note_count, chord_note_count());
    if (natural_note_count == 0 || target_note_count <= natural_note_count) {
        return chord;
    }

    // Repeat the chord's actual voicing upward, always choosing the nearest
    // available chord tone. This preserves extensions and inversions instead
    // of reducing them to a pitch-class formula. If a very high app octave
    // would exceed MIDI note 127, shift the complete expanded voicing down by
    // octaves so its intervals and ordering remain intact.
    std::array<int, Chord::max_notes> expanded{};
    for (std::size_t index = 0; index < natural_note_count; ++index) {
        expanded[index] = chord.midi_notes[index];
    }
    for (std::size_t index = natural_note_count; index < target_note_count; ++index) {
        const int previous = expanded[index - 1];
        int next = std::numeric_limits<int>::max();
        for (std::size_t source = 0; source < natural_note_count; ++source) {
            int candidate = expanded[source];
            while (candidate <= previous) {
                candidate += 12;
            }
            next = std::min(next, candidate);
        }
        expanded[index] = next;
    }
    while (expanded[target_note_count - 1] > 127) {
        for (std::size_t index = 0; index < target_note_count; ++index) {
            expanded[index] -= 12;
        }
    }
    chord.note_count = target_note_count;
    for (std::size_t index = 0; index < target_note_count; ++index) {
        chord.midi_notes[index] = static_cast<std::uint8_t>(std::clamp(expanded[index], 0, 127));
    }
    return chord;
}

Chord SynthEngine::strum_chord_for_degree(
    std::uint8_t degree,
    ChordColor color,
    std::int8_t inversion,
    std::size_t string_count,
    float tone_offset) const {
    auto target = chord_for_degree(degree, color, inversion);
    const auto harmonic_note_count = target.note_count;
    const auto requested_string_count = string_count == 0
        ? harmonic_note_count
        : std::clamp(string_count, std::size_t{1}, Chord::max_notes);
    if (harmonic_note_count == 0) {
        return target;
    }

    std::array<int, Chord::max_notes> intervals{};
    std::size_t interval_count = 0;
    std::uint8_t root_note = target.midi_notes[0];
    bool found_root = false;
    for (std::size_t index = 0; index < harmonic_note_count; ++index) {
        const auto note = target.midi_notes[index];
        const auto pitch_class = static_cast<int>(note % 12);
        const auto interval = (pitch_class - static_cast<int>(target.root_pitch_class) + 12) % 12;
        bool duplicate = false;
        for (std::size_t existing = 0; existing < interval_count; ++existing) {
            duplicate = duplicate || intervals[existing] == interval;
        }
        if (!duplicate) {
            intervals[interval_count++] = interval;
        }
        if (!found_root && pitch_class == target.root_pitch_class) {
            root_note = note;
            found_root = true;
        }
    }
    std::sort(intervals.begin(), intervals.begin() + static_cast<std::ptrdiff_t>(interval_count));

    const auto safe_offset = std::clamp(tone_offset, 0.0f, 1.0f);
    const auto root_string_index = static_cast<int>(std::lround(
        safe_offset * static_cast<float>(requested_string_count - 1)));
    target.note_count = requested_string_count;
    for (std::size_t index = 0; index < requested_string_count; ++index) {
        const auto relative_step = static_cast<int>(index) - root_string_index;
        const auto divisor = static_cast<int>(interval_count);
        const auto octave = relative_step >= 0
            ? relative_step / divisor
            : -((-relative_step + divisor - 1) / divisor);
        const auto tone_index = relative_step - (octave * divisor);
        const auto semitones = intervals[static_cast<std::size_t>(tone_index)] + octave * 12;
        target.midi_notes[index] = static_cast<std::uint8_t>(std::clamp(
            static_cast<int>(root_note) + semitones,
            0,
            127));
    }
    return target;
}

bool SynthEngine::chord_on(std::uint8_t degree, ChordColor color, float velocity, std::int8_t inversion) noexcept {
    if (degree < 1 || degree > 7) {
        return false;
    }

    auto& pad = pads_[degree - 1];
    if (pad.active && !chord_off(degree)) {
        return false;
    }

    try {
        pad.chord = chord_for_degree(degree, color, inversion);
    } catch (...) {
        return false;
    }
    pad.note_active.fill(false);

    const float safe_velocity = std::clamp(velocity, 0.0f, 1.0f);
    std::array<std::uint32_t, Chord::max_notes> note_delays{};
    const float humanize_ms = chord_humanize_ms();
    if (humanize_ms > 0.0f && pad.chord.note_count > 1) {
        // Randomize who enters first on every press, then distribute the
        // remaining musicians across the selected window. One voice always
        // starts immediately, preserving the tactile response of the pad.
        std::array<std::size_t, Chord::max_notes> entrance_order{};
        for (std::size_t index = 0; index < pad.chord.note_count; ++index) {
            entrance_order[index] = index;
        }
        const auto next_random = [&]() noexcept {
            chord_humanize_random_state_ ^= chord_humanize_random_state_ << 13u;
            chord_humanize_random_state_ ^= chord_humanize_random_state_ >> 17u;
            chord_humanize_random_state_ ^= chord_humanize_random_state_ << 5u;
            return chord_humanize_random_state_;
        };
        for (std::size_t remaining = pad.chord.note_count; remaining > 1; --remaining) {
            const auto swap_index = static_cast<std::size_t>(next_random()) % remaining;
            std::swap(entrance_order[remaining - 1], entrance_order[swap_index]);
        }
        const float maximum_samples = humanize_ms * 0.001f * static_cast<float>(sample_rate_);
        const float spacing = maximum_samples / static_cast<float>(pad.chord.note_count - 1);
        for (std::size_t rank = 1; rank < pad.chord.note_count; ++rank) {
            const float random_unit = static_cast<float>(next_random() & 0x00FFFFFFu) / 16777215.0f;
            const float jitter = (random_unit - 0.5f) * spacing * 0.55f;
            const float delayed = std::clamp((spacing * static_cast<float>(rank)) + jitter,
                1.0f, maximum_samples);
            note_delays[entrance_order[rank]] = static_cast<std::uint32_t>(std::lround(delayed));
        }
    }
    for (std::size_t i = 0; i < pad.chord.note_count; ++i) {
        Event event;
        event.type = EventType::NoteOn;
        event.note = pad.chord.midi_notes[i];
        event.value = safe_velocity;
        event.delay_samples = note_delays[i];
        if (!enqueue(event)) {
            return false;
        }
        pad.note_active[i] = true;
    }

    pad.active = true;
    return true;
}

bool SynthEngine::chord_morph(
    std::uint8_t degree,
    ChordColor color,
    float velocity,
    std::int8_t inversion) noexcept {
    if (degree < 1 || degree > 7) {
        return false;
    }

    auto& pad = pads_[degree - 1];
    if (!pad.active) {
        return chord_on(degree, color, velocity, inversion);
    }

    const bool full_chord_active = std::all_of(
        pad.note_active.begin(),
        pad.note_active.begin() + static_cast<std::ptrdiff_t>(pad.chord.note_count),
        [](bool active) { return active; });
    if (!full_chord_active) {
        return chord_off(degree) && chord_on(degree, color, velocity, inversion);
    }

    Chord target;
    try {
        target = chord_for_degree(degree, color, inversion);
    } catch (...) {
        return false;
    }

    std::array<bool, Chord::max_notes> old_used{};
    std::array<bool, Chord::max_notes> new_used{};
    for (std::size_t old_index = 0; old_index < pad.chord.note_count; ++old_index) {
        for (std::size_t new_index = 0; new_index < target.note_count; ++new_index) {
            if (!new_used[new_index] && pad.chord.midi_notes[old_index] == target.midi_notes[new_index]) {
                old_used[old_index] = true;
                new_used[new_index] = true;
                break;
            }
        }
    }

    const float safe_velocity = std::clamp(velocity, 0.0f, 1.0f);
    while (true) {
        std::size_t best_old = Chord::max_notes;
        std::size_t best_new = Chord::max_notes;
        int best_distance = std::numeric_limits<int>::max();
        for (std::size_t old_index = 0; old_index < pad.chord.note_count; ++old_index) {
            if (old_used[old_index]) {
                continue;
            }
            for (std::size_t new_index = 0; new_index < target.note_count; ++new_index) {
                if (new_used[new_index]) {
                    continue;
                }
                const int distance = std::abs(
                    static_cast<int>(pad.chord.midi_notes[old_index]) -
                    static_cast<int>(target.midi_notes[new_index]));
                if (distance < best_distance) {
                    best_distance = distance;
                    best_old = old_index;
                    best_new = new_index;
                }
            }
        }
        if (best_old == Chord::max_notes || best_new == Chord::max_notes) {
            break;
        }
        Event event;
        event.type = EventType::NoteMorph;
        event.note = pad.chord.midi_notes[best_old];
        event.target_note = target.midi_notes[best_new];
        event.value = safe_velocity;
        if (!enqueue(event)) {
            return false;
        }
        old_used[best_old] = true;
        new_used[best_new] = true;
    }

    for (std::size_t old_index = 0; old_index < pad.chord.note_count; ++old_index) {
        if (!old_used[old_index]) {
            Event event;
            event.type = EventType::NoteOff;
            event.note = pad.chord.midi_notes[old_index];
            if (!enqueue(event)) {
                return false;
            }
        }
    }
    for (std::size_t new_index = 0; new_index < target.note_count; ++new_index) {
        if (!new_used[new_index]) {
            Event event;
            event.type = EventType::LegatoNoteOn;
            event.note = target.midi_notes[new_index];
            event.value = safe_velocity;
            if (!enqueue(event)) {
                return false;
            }
        }
    }

    pad.chord = std::move(target);
    pad.note_active.fill(false);
    for (std::size_t index = 0; index < pad.chord.note_count; ++index) {
        pad.note_active[index] = true;
    }
    return true;
}

bool SynthEngine::chord_strum_note(
    std::uint8_t degree,
    std::size_t note_index,
    ChordColor color,
    float velocity,
    std::int8_t inversion,
    std::size_t string_count,
    float tone_offset,
    bool polyphonic,
    bool waterfall) noexcept {
    if (degree < 1 || degree > 7) {
        return false;
    }

    Chord target;
    try {
        target = strum_chord_for_degree(degree, color, inversion, string_count, tone_offset);
    } catch (...) {
        return false;
    }
    const auto requested_string_count = target.note_count;
    if (note_index >= requested_string_count || requested_string_count == 0) {
        return false;
    }

    auto& pad = pads_[degree - 1];
    bool same_chord = pad.active && pad.chord.note_count == target.note_count;
    if (same_chord) {
        for (std::size_t index = 0; index < target.note_count; ++index) {
            if (pad.chord.midi_notes[index] != target.midi_notes[index]) {
                same_chord = false;
                break;
            }
        }
    }
    if (!same_chord) {
        if (pad.active) {
            for (std::size_t index = 0; index < pad.chord.note_count; ++index) {
                if (!pad.note_active[index]) {
                    continue;
                }
                Event stop;
                stop.type = EventType::StopNote;
                stop.note = pad.chord.midi_notes[index];
                if (!enqueue(stop)) {
                    return false;
                }
            }
        }
        pad.chord = std::move(target);
        pad.note_active.fill(false);
        pad.active = true;
    }

    // The newest string is the only held voice. Mono stops its predecessor;
    // Poly moves it into a short release tail so notes overlap like harp
    // strings without accumulating at full sustain.
    for (std::size_t index = 0; index < pad.chord.note_count; ++index) {
        if (index == note_index || !pad.note_active[index]) {
            continue;
        }
        Event off;
        off.type = waterfall ? EventType::WaterfallDamp :
            (polyphonic ? EventType::StrumDamp : EventType::StopNote);
        off.note = pad.chord.midi_notes[index];
        if (!enqueue(off)) {
            return false;
        }
        pad.note_active[index] = false;
    }

    Event event;
    event.type = pad.note_active[note_index] ? EventType::RetriggerNote : EventType::NoteOn;
    event.note = pad.chord.midi_notes[note_index];
    event.value = std::clamp(velocity, 0.0f, 1.0f);
    if (!enqueue(event)) {
        return false;
    }
    pad.note_active[note_index] = true;
    return true;
}

std::size_t SynthEngine::active_strum_note_count(std::uint8_t degree) const noexcept {
    if (degree < 1 || degree > 7) {
        return 0;
    }
    const auto& pad = pads_[degree - 1];
    return static_cast<std::size_t>(std::count(pad.note_active.begin(), pad.note_active.end(), true));
}

bool SynthEngine::chord_off(std::uint8_t degree) noexcept {
    if (degree < 1 || degree > 7) {
        return false;
    }

    auto& pad = pads_[degree - 1];
    if (!pad.active) {
        return true;
    }

    for (std::size_t i = 0; i < pad.chord.note_count; ++i) {
        if (!pad.note_active[i]) {
            continue;
        }
        Event event;
        event.type = EventType::NoteOff;
        event.note = pad.chord.midi_notes[i];
        if (!enqueue(event)) {
            return false;
        }
    }
    pad.note_active.fill(false);
    pad.active = false;
    return true;
}

bool SynthEngine::all_notes_off() noexcept {
    for (auto& pad : pads_) {
        pad.note_active.fill(false);
        pad.active = false;
    }
    Event event;
    event.type = EventType::AllNotesOff;
    return enqueue(event);
}

void SynthEngine::render(float* output, std::size_t frame_count) noexcept {
    if (output == nullptr) {
        return;
    }

    consume_events();
    for (std::size_t frame = 0; frame < frame_count; ++frame) {
        float mono = 0.0f;
        std::size_t active_voice_count = 0;
        for (auto& voice : voices_) {
            if (voice.stage != EnvelopeStage::Idle) {
                const bool audible_now = voice.start_delay_samples == 0;
                mono += render_voice(voice);
                active_voice_count += audible_now ? 1u : 0u;
            }
        }

        const std::array<const LfoSettings*, 2> global_lfos{&patch_.lfo, &patch_.lfo2};
        for (std::size_t lfo_index = 0; lfo_index < global_lfos.size(); ++lfo_index) {
            global_lfo_phase_[lfo_index] += global_lfos[lfo_index]->rate_hz / sample_rate_;
            if (global_lfo_phase_[lfo_index] >= 1.0) {
                global_lfo_phase_[lfo_index] -= std::floor(global_lfo_phase_[lfo_index]);
                global_lfo_random_state_ = (global_lfo_random_state_ * 1664525u) + 1013904223u;
                global_lfo_random_[lfo_index] =
                    (static_cast<float>((global_lfo_random_state_ >> 8u) & 0x00FFFFFFu) / 8388607.5f) - 1.0f;
            }
        }

        if (active_voice_count > 0) {
            // Average rather than RMS-normalize voices, but de-zipper changes to
            // the divisor. A newly allocated voice starts near silence; counting
            // it at full weight immediately used to make the existing chord jump
            // down by as much as 50% in one sample during pad/color changes.
            const float target_mix_gain = 1.0f / static_cast<float>(active_voice_count);
            if (voices_were_silent_) {
                voice_mix_gain_ = target_mix_gain;
                voices_were_silent_ = false;
            } else {
                voice_mix_gain_ += (target_mix_gain - voice_mix_gain_) *
                    voice_mix_smoothing_coefficient_;
            }
            mono *= voice_mix_gain_;
        } else {
            // No crossfade is required across actual silence. Prepare the correct
            // normalization immediately when the next chord begins.
            voices_were_silent_ = true;
            voice_mix_gain_ = 1.0f;
        }
        float left = 0.0f;
        float right = 0.0f;
        process_effects(mono, left, right);
        left *= master_gain_;
        right *= master_gain_;

        // Leave conversion/headphone headroom and ease into gain reduction over
        // 1 ms. The soft knee catches the leading transient while the linked
        // stereo limiter settles, avoiding the gritty modulation of an
        // instantaneous per-sample brick wall.
        const float peak = std::max(std::abs(left), std::abs(right));
        const float target_gain = peak > output_limiter_threshold
            ? output_limiter_threshold / peak
            : 1.0f;
        if (target_gain < limiter_gain_) {
            limiter_gain_ += (target_gain - limiter_gain_) * limiter_attack_coefficient_;
        } else {
            limiter_gain_ += (target_gain - limiter_gain_) * limiter_release_coefficient_;
        }
        output[frame * 2] = soft_limit_output(left * limiter_gain_);
        output[(frame * 2) + 1] = soft_limit_output(right * limiter_gain_);
    }
    // Capture the instrument before adding the monitor-only metronome.
    recorder_->push_interleaved(output, frame_count);

    if (metronome_enabled_) {
        const double samples_per_beat = sample_rate_ * 60.0 / static_cast<double>(bpm_);
        const float envelope_decay = static_cast<float>(std::exp(-1.0 / (0.018 * sample_rate_)));
        for (std::size_t frame = 0; frame < frame_count; ++frame) {
            if (metronome_samples_until_beat_ <= 0.0) {
                const bool accent = metronome_beat_index_ == 0;
                metronome_frequency_ = accent ? 1320.0 : 880.0;
                metronome_envelope_ = accent ? 0.24f : 0.15f;
                metronome_phase_ = 0.0;
                metronome_beat_index_ = static_cast<std::uint8_t>((metronome_beat_index_ + 1) % 4);
                metronome_samples_until_beat_ += samples_per_beat;
            }
            const float click = static_cast<float>(std::sin(metronome_phase_ * 2.0 * pi)) * metronome_envelope_;
            metronome_phase_ += metronome_frequency_ / sample_rate_;
            if (metronome_phase_ >= 1.0) {
                metronome_phase_ -= 1.0;
            }
            metronome_envelope_ *= envelope_decay;
            metronome_samples_until_beat_ -= 1.0;
            output[frame * 2] = soft_limit_output(output[frame * 2] + click);
            output[(frame * 2) + 1] = soft_limit_output(output[(frame * 2) + 1] + click);
        }
    }
}

bool SynthEngine::start_recording(const std::string& path) {
    return recorder_->start(path, static_cast<std::uint32_t>(std::lround(sample_rate_)));
}

bool SynthEngine::stop_recording() noexcept {
    return recorder_->stop();
}

bool SynthEngine::is_recording() const noexcept {
    return recorder_->is_recording();
}

std::uint64_t SynthEngine::recorded_frame_count() const noexcept {
    return recorder_->captured_frame_count();
}

std::uint64_t SynthEngine::recording_dropped_frame_count() const noexcept {
    return recorder_->dropped_frame_count();
}

std::uint64_t SynthEngine::dropped_event_count() const noexcept {
    return dropped_events_.load(std::memory_order_relaxed);
}

bool SynthEngine::enqueue(const Event& event) noexcept {
    if (!events_->push(event)) {
        dropped_events_.fetch_add(1, std::memory_order_relaxed);
        return false;
    }
    return true;
}

void SynthEngine::consume_events() noexcept {
    Event event;
    while (events_->pop(event)) {
        switch (event.type) {
        case EventType::NoteOn:
            start_note(event.note, event.value, event.delay_samples);
            break;
        case EventType::RetriggerNote:
            retrigger_note(event.note, event.value, event.delay_samples);
            break;
        case EventType::LegatoNoteOn:
            start_note_legato(event.note, event.value);
            break;
        case EventType::NoteMorph:
            morph_note(event.note, event.target_note, event.value);
            break;
        case EventType::NoteOff:
            release_note(event.note);
            break;
        case EventType::StrumDamp:
            damp_strum_note(event.note);
            break;
        case EventType::WaterfallDamp:
            damp_waterfall_note(event.note);
            break;
        case EventType::StopNote:
            stop_note_immediately(event.note);
            break;
        case EventType::AllNotesOff:
            for (auto& voice : voices_) {
                if (voice.stage != EnvelopeStage::Idle) {
                    voice.hold_count = 0;
                    voice.start_delay_samples = 0;
                    voice.release_step = voice.envelope_level /
                        static_cast<float>(std::max(1.0, patch_.envelope.release_seconds * sample_rate_));
                    voice.filter_release_step = voice.filter_envelope_level /
                        static_cast<float>(std::max(1.0, patch_.filter_envelope.release_seconds * sample_rate_));
                    voice.stage = EnvelopeStage::Release;
                    voice.filter_stage = EnvelopeStage::Release;
                }
            }
            break;
        case EventType::MasterGain:
            master_gain_ = event.value;
            break;
        case EventType::Patch:
            patch_ = event.patch;
            break;
        case EventType::SampleLayer:
            if (event.layer < sample_layers_.size()) {
                // Loaded samples only change between UI actions. Stop existing
                // sample cursors so no voice can retain a pointer to replaced data.
                for (auto& voice : voices_) {
                    voice.sample_active[event.layer] = false;
                }
                sample_layers_[event.layer] = event.sample_data;
            }
            break;
        case EventType::MaxVoices:
            max_voice_count_ = std::clamp<std::size_t>(
                static_cast<std::size_t>(std::lround(event.value)), 1, max_voices);
            for (std::size_t index = max_voice_count_; index < voices_.size(); ++index) {
                voices_[index] = Voice{};
            }
            break;
        case EventType::Tempo:
            bpm_ = std::clamp(event.value, 40.0f, 300.0f);
            break;
        case EventType::MetronomeEnable:
            metronome_enabled_ = event.value >= 0.5f;
            metronome_samples_until_beat_ = 0.0;
            metronome_beat_index_ = 0;
            metronome_envelope_ = 0.0f;
            break;
        }
    }
}

void SynthEngine::start_note(std::uint8_t note, float velocity, std::uint32_t delay_samples) noexcept {
    for (auto& voice : voices_) {
        if (voice.note == note && voice.stage != EnvelopeStage::Idle) {
            if (voice.stage == EnvelopeStage::Release) {
                // A quick pad tap or pattern step commonly queues NoteOff and
                // NoteOn before the next audio callback. Release has already
                // relinquished this owner's hold, so this is a fresh strike,
                // not another owner sharing an already-held pitch. Route it
                // through the full retrigger path to re-excite physical strings,
                // reset mallet/hammer age, restart envelopes, and reset phase.
                voice.hold_count = 1;
                retrigger_note(note, velocity, delay_samples);
                return;
            }
            voice.hold_count = static_cast<std::uint8_t>(std::min<int>(voice.hold_count + 1, 255));
            voice.velocity = std::max(voice.velocity, velocity);
            return;
        }
    }

    auto& voice = voice_for_note(note);
    begin_retrigger_tail(voice);
    voice.note = note;
    voice.velocity = velocity;
    voice.phase = patch_.oscillator.phase_reset
        ? 0.0
        : std::fmod(static_cast<double>(voice_age_ + 1u) * 0.6180339887498949, 1.0);
    voice.base_frequency = midi_note_frequency(note);
    voice.target_frequency = voice.base_frequency;
    voice.frequency_step = 0.0;
    voice.glide_samples_remaining = 0;
    voice.phase_increment = voice.base_frequency / sample_rate_;
    voice.lfo_phase = 0.0;
    voice.lfo2_phase = 0.0;
    voice.lfo_random = 0.0f;
    voice.lfo2_random = 0.0f;
    voice.envelope_level = 0.0f;
    voice.release_step = 0.0f;
    voice.filter_envelope_level = 0.0f;
    voice.filter_release_step = 0.0f;
    voice.filter_ic1 = 0.0f;
    voice.filter_ic2 = 0.0f;
    voice.morph_gain = 1.0f;
    voice.morph_gain_step = 0.0f;
    voice.noise_state = 0x9E3779B9u ^ (static_cast<std::uint32_t>(note) << 16u) ^ static_cast<std::uint32_t>(voice_age_ + 1u);
    const float drift_unit = (static_cast<float>((voice.noise_state >> 8u) & 0x00FFFFFFu) / 8388607.5f) - 1.0f;
    voice.drift_ratio = static_cast<float>(std::pow(2.0, (patch_.oscillator.drift_cents * drift_unit) / 1200.0));
    voice.hold_count = 1;
    voice.age = ++voice_age_;
    voice.samples_since_start = 0;
    voice.start_delay_samples = delay_samples;
    voice.stage = EnvelopeStage::Attack;
    voice.filter_stage = EnvelopeStage::Attack;
    initialize_plucked_string(voice, false);
    initialize_sample_playback(voice);
}

void SynthEngine::retrigger_note(std::uint8_t note, float velocity, std::uint32_t delay_samples) noexcept {
    for (auto& voice : voices_) {
        if (voice.note != note || voice.stage == EnvelopeStage::Idle) {
            continue;
        }
        begin_retrigger_tail(voice);
        voice.velocity = std::clamp(velocity, 0.0f, 1.0f);
        if (patch_.oscillator.phase_reset) {
            voice.phase = 0.0;
        }
        if (patch_.lfo.retrigger) {
            voice.lfo_phase = 0.0;
        }
        if (patch_.lfo2.retrigger) {
            voice.lfo2_phase = 0.0;
        }
        voice.envelope_level = 0.0f;
        voice.release_step = 0.0f;
        voice.filter_envelope_level = 0.0f;
        voice.filter_release_step = 0.0f;
        voice.filter_ic1 = 0.0f;
        voice.filter_ic2 = 0.0f;
        voice.morph_gain = 1.0f;
        voice.morph_gain_step = 0.0f;
        voice.age = ++voice_age_;
        voice.samples_since_start = 0;
        voice.start_delay_samples = delay_samples;
        voice.stage = EnvelopeStage::Attack;
        voice.filter_stage = EnvelopeStage::Attack;
        initialize_plucked_string(voice, false);
        initialize_sample_playback(voice);
        return;
    }
    start_note(note, velocity, delay_samples);
}

void SynthEngine::start_note_legato(std::uint8_t note, float velocity) noexcept {
    for (auto& voice : voices_) {
        if (voice.note == note && voice.stage != EnvelopeStage::Idle) {
            voice.hold_count = static_cast<std::uint8_t>(std::min<int>(voice.hold_count + 1, 255));
            voice.velocity = std::max(voice.velocity, velocity);
            if (voice.stage == EnvelopeStage::Release) {
                voice.stage = voice.envelope_level > patch_.envelope.sustain_level
                    ? EnvelopeStage::Decay
                    : EnvelopeStage::Sustain;
            }
            return;
        }
    }

    float reference_level = patch_.envelope.sustain_level;
    double reference_phase = 0.0;
    for (const auto& voice : voices_) {
        if (voice.stage != EnvelopeStage::Idle && voice.envelope_level >= reference_level) {
            reference_level = voice.envelope_level;
            reference_phase = voice.phase;
        }
    }

    auto& voice = voice_for_note(note);
    begin_retrigger_tail(voice);
    voice.note = note;
    voice.velocity = velocity;
    voice.phase = reference_phase;
    voice.base_frequency = midi_note_frequency(note);
    voice.target_frequency = voice.base_frequency;
    voice.frequency_step = 0.0;
    voice.glide_samples_remaining = 0;
    voice.phase_increment = voice.base_frequency / sample_rate_;
    voice.lfo_phase = 0.0;
    voice.lfo2_phase = 0.0;
    voice.lfo_random = 0.0f;
    voice.lfo2_random = 0.0f;
    voice.envelope_level = std::clamp(reference_level, 0.0f, 1.0f);
    voice.release_step = 0.0f;
    voice.filter_envelope_level = patch_.filter_envelope.sustain_level;
    voice.filter_release_step = 0.0f;
    voice.filter_ic1 = 0.0f;
    voice.filter_ic2 = 0.0f;
    voice.morph_gain = 0.0f;
    voice.morph_gain_step = 1.0f / static_cast<float>(std::max(1.0, sample_rate_ * 0.035));
    voice.noise_state = 0x9E3779B9u ^ (static_cast<std::uint32_t>(note) << 16u) ^
        static_cast<std::uint32_t>(voice_age_ + 1u);
    const float drift_unit = (static_cast<float>((voice.noise_state >> 8u) & 0x00FFFFFFu) / 8388607.5f) - 1.0f;
    voice.drift_ratio = static_cast<float>(std::pow(2.0, (patch_.oscillator.drift_cents * drift_unit) / 1200.0));
    voice.hold_count = 1;
    voice.age = ++voice_age_;
    // A legato color change must not create a fresh pick, hammer, or breath
    // transient. Start the new spectral voice inside its settled portion.
    voice.samples_since_start = static_cast<std::uint64_t>(sample_rate_ * 0.25);
    voice.start_delay_samples = 0;
    voice.stage = voice.envelope_level > patch_.envelope.sustain_level
        ? EnvelopeStage::Decay
        : EnvelopeStage::Sustain;
    voice.filter_stage = EnvelopeStage::Sustain;
    voice.sample_active.fill(false);
    initialize_plucked_string(voice, true);
}

void SynthEngine::initialize_plucked_string(Voice& voice, bool settled) noexcept {
    auto* string_buffer = string_buffer_for(voice);
    voice.string_write_index = 0;
    voice.string_previous = 0.0f;
    voice.body_mode_1_y1 = 0.0f;
    voice.body_mode_1_y2 = 0.0f;
    voice.body_mode_2_y1 = 0.0f;
    voice.body_mode_2_y2 = 0.0f;
    voice.body_mode_3_y1 = 0.0f;
    voice.body_mode_3_y2 = 0.0f;
    voice.model_noise_smooth = 0.0f;
    voice.model_noise_slow = 0.0f;

    if (patch_.oscillator.instrument_model != InstrumentModel::PluckedString &&
        patch_.oscillator.instrument_model != InstrumentModel::Harp) {
        std::fill_n(string_buffer, Voice::string_buffer_capacity, 0.0f);
        return;
    }

    const float brightness = std::clamp(patch_.oscillator.harmonic_mix, 0.0f, 1.0f);
    const bool is_harp = patch_.oscillator.instrument_model == InstrumentModel::Harp;
    const float frequency = static_cast<float>(std::max(20.0, voice.base_frequency));
    const float period = std::clamp(
        static_cast<float>(sample_rate_) / frequency,
        2.5f,
        static_cast<float>(Voice::string_buffer_capacity - 2));
    float smoothed_noise = 0.0f;
    float mean = 0.0f;

    for (std::size_t index = 0; index < Voice::string_buffer_capacity; ++index) {
        float excitation = 0.0f;
        if (settled) {
            // A color morph is a legato event. Seed a coherent, already-ringing
            // string rather than another noisy pick so its crossfade glides.
            excitation = 0.24f * static_cast<float>(
                std::sin((2.0 * pi * static_cast<double>(index)) / static_cast<double>(period)));
        } else {
            voice.noise_state = (voice.noise_state * 1664525u) + 1013904223u;
            const float white =
                (static_cast<float>((voice.noise_state >> 8u) & 0x00FFFFFFu) / 8388607.5f) - 1.0f;
            // Finger excitation is rounder; a plectrum retains more of the
            // broadband impulse. This is the initial displacement of the string,
            // not a continuous noise oscillator.
            const float smoothing = is_harp
                ? (0.60f - (0.32f * brightness))
                : (0.78f - (0.58f * brightness));
            smoothed_noise += (white - smoothed_noise) * (1.0f - smoothing);
            excitation = smoothed_noise *
                (is_harp ? (0.50f + (0.20f * brightness)) : (0.56f + (0.18f * brightness)));
        }
        string_buffer[index] = excitation;
        mean += excitation;
    }

    // Remove DC from the random displacement so the body resonators do not
    // receive an artificial thump.
    mean /= static_cast<float>(Voice::string_buffer_capacity);
    for (std::size_t index = 0; index < Voice::string_buffer_capacity; ++index) {
        string_buffer[index] -= mean;
    }
}

float* SynthEngine::string_buffer_for(Voice& voice) noexcept {
    const auto voice_index = static_cast<std::size_t>(&voice - voices_.data());
    return string_buffers_->data() + (voice_index * Voice::string_buffer_capacity);
}

void SynthEngine::morph_note(std::uint8_t source_note, std::uint8_t target_note, float velocity) noexcept {
    if (source_note == target_note) {
        return;
    }

    Voice* source = nullptr;
    Voice* existing_target = nullptr;
    for (auto& voice : voices_) {
        if (voice.stage == EnvelopeStage::Idle) {
            continue;
        }
        if (voice.note == source_note) {
            source = &voice;
        }
        if (voice.note == target_note) {
            existing_target = &voice;
        }
    }

    if (source == nullptr || source->hold_count > 1 || existing_target != nullptr) {
        release_note(source_note);
        start_note_legato(target_note, velocity);
        return;
    }

    source->note = target_note;
    source->velocity = std::max(source->velocity, velocity);
    source->target_frequency = midi_note_frequency(target_note);
    source->start_delay_samples = 0;
    source->glide_samples_remaining = static_cast<std::uint32_t>(
        std::max(1.0, sample_rate_ * patch_.oscillator.glide_seconds));
    source->frequency_step = (source->target_frequency - source->base_frequency) /
        static_cast<double>(source->glide_samples_remaining);
    source->age = ++voice_age_;
}

void SynthEngine::release_note(std::uint8_t note) noexcept {
    for (auto& voice : voices_) {
        if (voice.note == note && voice.stage != EnvelopeStage::Idle && voice.stage != EnvelopeStage::Release) {
            if (voice.hold_count > 1) {
                --voice.hold_count;
                continue;
            }
            voice.hold_count = 0;
            voice.start_delay_samples = 0;
            voice.release_step = voice.envelope_level /
                static_cast<float>(std::max(1.0, patch_.envelope.release_seconds * sample_rate_));
            voice.filter_release_step = voice.filter_envelope_level /
                static_cast<float>(std::max(1.0, patch_.filter_envelope.release_seconds * sample_rate_));
            voice.stage = EnvelopeStage::Release;
            voice.filter_stage = EnvelopeStage::Release;
        }
    }
}

void SynthEngine::damp_strum_note(std::uint8_t note) noexcept {
    for (auto& voice : voices_) {
        if (voice.note != note || voice.stage == EnvelopeStage::Idle || voice.stage == EnvelopeStage::Release) {
            continue;
        }
        voice.hold_count = 0;
        voice.start_delay_samples = 0;
        // Preserve an audible tail, but immediately place it behind the newly
        // plucked string and cap very long synth releases for harp-like motion.
        voice.velocity *= 0.68f;
        const auto release_seconds = std::clamp(patch_.envelope.release_seconds, 0.12f, 0.55f);
        voice.release_step = voice.envelope_level /
            static_cast<float>(std::max(1.0, release_seconds * sample_rate_));
        const auto filter_release_seconds = std::clamp(patch_.filter_envelope.release_seconds, 0.12f, 0.55f);
        voice.filter_release_step = voice.filter_envelope_level /
            static_cast<float>(std::max(1.0, filter_release_seconds * sample_rate_));
        voice.stage = EnvelopeStage::Release;
        voice.filter_stage = EnvelopeStage::Release;
    }
}

void SynthEngine::damp_waterfall_note(std::uint8_t note) noexcept {
    for (auto& voice : voices_) {
        if (voice.note != note || voice.stage == EnvelopeStage::Idle || voice.stage == EnvelopeStage::Release) {
            continue;
        }
        voice.hold_count = 0;
        voice.start_delay_samples = 0;
        voice.velocity *= 0.82f;
        const auto release_seconds = std::clamp(patch_.envelope.release_seconds * 1.8f, 0.8f, 4.5f);
        voice.release_step = voice.envelope_level /
            static_cast<float>(std::max(1.0, release_seconds * sample_rate_));
        voice.filter_release_step = voice.filter_envelope_level /
            static_cast<float>(std::max(1.0, release_seconds * sample_rate_));
        voice.stage = EnvelopeStage::Release;
        voice.filter_stage = EnvelopeStage::Release;
    }
}

void SynthEngine::stop_note_immediately(std::uint8_t note) noexcept {
    for (auto& voice : voices_) {
        if (voice.note != note || voice.stage == EnvelopeStage::Idle) {
            continue;
        }
        voice.hold_count = 0;
        // Mono strum and color replacement need to get out of the way quickly,
        // but zeroing an oscillator at an arbitrary phase produces a click.
        // Four milliseconds is effectively immediate to the player while still
        // allowing the waveform and loaded sample layers to reach silence.
        const float fade_samples = static_cast<float>(std::max(1.0, sample_rate_ * 0.004));
        voice.release_step = voice.envelope_level / fade_samples;
        voice.filter_release_step = voice.filter_envelope_level / fade_samples;
        voice.stage = EnvelopeStage::Release;
        voice.filter_stage = EnvelopeStage::Release;
        for (std::size_t layer = 0; layer < voice.sample_active.size(); ++layer) {
            if (!voice.sample_active[layer]) {
                continue;
            }
            voice.sample_release_step[layer] = voice.sample_envelope_level[layer] / fade_samples;
            voice.sample_stage[layer] = EnvelopeStage::Release;
        }
    }
}

void SynthEngine::initialize_sample_playback(Voice& voice) noexcept {
    for (std::size_t layer_index = 0; layer_index < sample_layers_.size(); ++layer_index) {
        const auto& data = sample_layers_[layer_index];
        const auto& settings = patch_.sample_layers[layer_index];
        if (!data || !settings.enabled || data->mono_samples.size() < 2) {
            voice.sample_active[layer_index] = false;
            voice.sample_stage[layer_index] = EnvelopeStage::Idle;
            continue;
        }
        const auto last = static_cast<double>(data->mono_samples.size() - 1);
        const double start = std::clamp<double>(settings.start_fraction * last, 0.0, last - 1.0);
        const double end = std::clamp<double>(settings.end_fraction * last, start + 1.0, last);
        voice.sample_forward[layer_index] = !settings.reverse;
        voice.sample_position[layer_index] = settings.reverse ? end : start;
        voice.sample_active[layer_index] = true;
        voice.sample_envelope_level[layer_index] = 0.0f;
        voice.sample_release_step[layer_index] = 0.0f;
        voice.sample_stage[layer_index] = EnvelopeStage::Attack;
    }
}

float SynthEngine::next_sample_envelope(Voice& voice, std::size_t layer) noexcept {
    const auto& settings = patch_.sample_layers[layer];
    auto& stage = voice.sample_stage[layer];
    auto& level = voice.sample_envelope_level[layer];
    if (voice.stage == EnvelopeStage::Release && stage != EnvelopeStage::Release && stage != EnvelopeStage::Idle) {
        voice.sample_release_step[layer] = level /
            static_cast<float>(std::max(1.0, settings.release_seconds * sample_rate_));
        stage = EnvelopeStage::Release;
    }
    switch (stage) {
    case EnvelopeStage::Idle:
        return 0.0f;
    case EnvelopeStage::Attack:
        level += 1.0f / static_cast<float>(std::max(1.0, settings.attack_seconds * sample_rate_));
        if (level >= 1.0f) { level = 1.0f; stage = EnvelopeStage::Decay; }
        break;
    case EnvelopeStage::Decay:
        level -= (1.0f - settings.sustain_level) /
            static_cast<float>(std::max(1.0, settings.decay_seconds * sample_rate_));
        if (level <= settings.sustain_level) { level = settings.sustain_level; stage = EnvelopeStage::Sustain; }
        break;
    case EnvelopeStage::Sustain:
        level = settings.sustain_level;
        break;
    case EnvelopeStage::Release:
        level = std::max(0.0f, level - voice.sample_release_step[layer]);
        if (level <= 0.0f) { level = 0.0f; stage = EnvelopeStage::Idle; }
        break;
    }
    return level;
}

float SynthEngine::render_sample_layers(Voice& voice) noexcept {
    float mixed = 0.0f;
    for (std::size_t layer_index = 0; layer_index < sample_layers_.size(); ++layer_index) {
        if (!voice.sample_active[layer_index]) {
            continue;
        }
        const auto& data = sample_layers_[layer_index];
        const auto& settings = patch_.sample_layers[layer_index];
        if (!data || !settings.enabled || data->mono_samples.size() < 2) {
            voice.sample_active[layer_index] = false;
            continue;
        }
        const auto last = static_cast<double>(data->mono_samples.size() - 1);
        const double start = std::clamp<double>(settings.start_fraction * last, 0.0, last - 1.0);
        const double end = std::clamp<double>(settings.end_fraction * last, start + 1.0, last);
        double& position = voice.sample_position[layer_index];
        position = std::clamp(position, start, end);
        const auto first = static_cast<std::size_t>(position);
        const auto second = std::min(first + 1, data->mono_samples.size() - 1);
        const float fraction = static_cast<float>(position - static_cast<double>(first));
        const float value = data->mono_samples[first] +
            ((data->mono_samples[second] - data->mono_samples[first]) * fraction);
        const float velocity_compensation = settings.velocity_sensitive
            ? 1.0f
            : 1.0f / std::max(0.05f, voice.velocity);
        mixed += value * settings.gain * velocity_compensation * next_sample_envelope(voice, layer_index);

        const double semitones = settings.tune_semitones +
            (settings.follow_pitch ? static_cast<double>(voice.note) - settings.root_note : 0.0);
        const double step = (static_cast<double>(data->sample_rate) / sample_rate_) *
            std::pow(2.0, semitones / 12.0);
        position += voice.sample_forward[layer_index] ? step : -step;
        const bool reached_end = voice.sample_forward[layer_index] && position >= end;
        const bool reached_start = !voice.sample_forward[layer_index] && position <= start;
        if (!reached_end && !reached_start) {
            continue;
        }
        switch (settings.loop_mode) {
        case SampleLoopMode::Off:
            voice.sample_active[layer_index] = false;
            voice.sample_stage[layer_index] = EnvelopeStage::Idle;
            break;
        case SampleLoopMode::Forward:
            voice.sample_forward[layer_index] = !settings.reverse;
            position = settings.reverse ? end : start;
            break;
        case SampleLoopMode::PingPong:
            voice.sample_forward[layer_index] = !voice.sample_forward[layer_index];
            position = std::clamp(position, start, end);
            break;
        }
    }
    return mixed;
}

SynthEngine::Voice& SynthEngine::voice_for_note(std::uint8_t note) noexcept {
    const auto voice_end = voices_.begin() + static_cast<std::ptrdiff_t>(max_voice_count_);
    for (auto voice = voices_.begin(); voice != voice_end; ++voice) {
        if (voice->note == note && voice->stage != EnvelopeStage::Idle) {
            return *voice;
        }
    }
    for (auto voice = voices_.begin(); voice != voice_end; ++voice) {
        if (voice->stage == EnvelopeStage::Idle) {
            return *voice;
        }
    }
    return *std::min_element(voices_.begin(), voice_end, [](const Voice& left, const Voice& right) {
        return left.age < right.age;
    });
}

void SynthEngine::begin_retrigger_tail(Voice& voice) noexcept {
    // A repeated note used to reset its phase, filter, and envelope to zero in
    // one sample. Preserve the last rendered value for four milliseconds while
    // the fresh attack rises, avoiding a crack without blurring the transient.
    if (std::abs(voice.last_output) <= 0.00001f) {
        voice.retrigger_tail = 0.0f;
        voice.retrigger_tail_samples = 0;
        return;
    }
    voice.retrigger_tail = voice.last_output;
    voice.retrigger_tail_total = static_cast<std::uint32_t>(
        std::max(1.0, sample_rate_ * 0.004));
    voice.retrigger_tail_samples = voice.retrigger_tail_total;
}

float SynthEngine::apply_retrigger_tail(Voice& voice, float output) noexcept {
    if (voice.retrigger_tail_samples > 0) {
        const float tail_gain = static_cast<float>(voice.retrigger_tail_samples) /
            static_cast<float>(voice.retrigger_tail_total);
        output += voice.retrigger_tail * tail_gain;
        --voice.retrigger_tail_samples;
        if (voice.retrigger_tail_samples == 0) {
            voice.retrigger_tail = 0.0f;
        }
    }
    voice.last_output = output;
    return output;
}

float SynthEngine::render_voice(Voice& voice) noexcept {
    if (voice.start_delay_samples > 0) {
        --voice.start_delay_samples;
        return apply_retrigger_tail(voice, 0.0f);
    }
    const float envelope = next_envelope(voice);
    if (voice.stage == EnvelopeStage::Idle) {
        return apply_retrigger_tail(voice, 0.0f);
    }
    const float filter_envelope = next_filter_envelope(voice);

    if (voice.glide_samples_remaining > 0) {
        voice.base_frequency += voice.frequency_step;
        --voice.glide_samples_remaining;
        if (voice.glide_samples_remaining == 0) {
            voice.base_frequency = voice.target_frequency;
            voice.frequency_step = 0.0;
        }
    }
    if (voice.morph_gain < 1.0f) {
        voice.morph_gain = std::min(1.0f, voice.morph_gain + voice.morph_gain_step);
    }

    const auto lfo1_phase = patch_.lfo.retrigger ? voice.lfo_phase : global_lfo_phase_[0];
    const auto lfo2_phase = patch_.lfo2.retrigger ? voice.lfo2_phase : global_lfo_phase_[1];
    const float lfo1 = lfo_sample(
        patch_.lfo, lfo1_phase, patch_.lfo.retrigger ? voice.lfo_random : global_lfo_random_[0]);
    const float lfo2 = lfo_sample(
        patch_.lfo2, lfo2_phase, patch_.lfo2.retrigger ? voice.lfo2_random : global_lfo_random_[1]);

    float pitch_semitones = patch_.lfo.pitch_depth_semitones * lfo1;
    float filter_octaves = patch_.lfo.filter_depth_octaves * lfo1;
    float amplitude_gain = 1.0f;
    float timbre_modulation = 0.0f;
    const auto apply_modulation = [&](const LfoSettings& settings, float value) {
        switch (settings.destination) {
        case LfoDestination::Pitch:
            pitch_semitones += settings.amount * 2.0f * value;
            break;
        case LfoDestination::Filter:
            filter_octaves += settings.amount * 4.0f * value;
            break;
        case LfoDestination::Amplitude:
            amplitude_gain *= 1.0f - (settings.amount * 0.5f) + (settings.amount * 0.5f * value);
            break;
        case LfoDestination::Timbre:
            timbre_modulation += settings.amount * 0.5f * value;
            break;
        }
    };
    apply_modulation(patch_.lfo, lfo1);
    apply_modulation(patch_.lfo2, lfo2);
    const double pitch_ratio = std::pow(2.0, pitch_semitones / 12.0);
    voice.phase_increment = (voice.base_frequency * voice.drift_ratio * pitch_ratio) / sample_rate_;

    float sample = 0.0f;
    const float phase = static_cast<float>(voice.phase);
    const float fundamental_hz = static_cast<float>(voice.phase_increment * sample_rate_);
    const float age_seconds = static_cast<float>(voice.samples_since_start) / static_cast<float>(sample_rate_);
    const float brightness = std::clamp(patch_.oscillator.harmonic_mix, 0.0f, 1.0f);
    voice.noise_state = (voice.noise_state * 1664525u) + 1013904223u;
    const float noise = (static_cast<float>((voice.noise_state >> 8u) & 0x00FFFFFFu) / 8388607.5f) - 1.0f;
    const auto partial = [&](float ratio, float amplitude) {
        if (fundamental_hz * ratio >= static_cast<float>(sample_rate_ * 0.45)) {
            return 0.0f;
        }
        return amplitude * static_cast<float>(std::sin(phase * 2.0f * static_cast<float>(pi) * ratio));
    };
    // Two low-pass states form a smooth turbulence band. Earlier models used
    // raw/high-passed white noise, whose isolated full-scale samples could be
    // heard as crackle rather than breath, pick or mallet texture.
    voice.model_noise_smooth += (noise - voice.model_noise_smooth) * 0.35f;
    voice.model_noise_slow += (voice.model_noise_smooth - voice.model_noise_slow) * 0.035f;
    const float breath_noise = (voice.model_noise_smooth - voice.model_noise_slow) * 1.35f;
    const float soft_excitation_noise =
        (voice.model_noise_smooth * 0.72f) + (voice.model_noise_slow * 0.28f);
    const auto body_mode = [&](float input, float frequency, float radius, float& y1, float& y2) {
        const float coefficient = 2.0f * radius * static_cast<float>(
            std::cos((2.0 * pi * static_cast<double>(frequency)) / sample_rate_));
        const float output = ((1.0f - radius) * input) + (coefficient * y1) -
            ((radius * radius) * y2);
        y2 = y1;
        y1 = std::clamp(output, -3.0f, 3.0f);
        return y1;
    };

    switch (patch_.oscillator.instrument_model) {
    case InstrumentModel::PluckedString:
    case InstrumentModel::Harp: {
        const bool is_harp = patch_.oscillator.instrument_model == InstrumentModel::Harp;
        auto* string_buffer = string_buffer_for(voice);
        // Extended Karplus-Strong string: fractional delay allows the existing
        // glide system to retune the string smoothly, while averaging in the
        // feedback loop progressively removes high frequencies like a real
        // vibrating string losing energy.
        const float delay_samples = std::clamp(
            (static_cast<float>(sample_rate_) / std::max(fundamental_hz, 20.0f)) - 0.5f,
            2.0f,
            static_cast<float>(Voice::string_buffer_capacity - 2));
        float read_position = static_cast<float>(voice.string_write_index) - delay_samples;
        while (read_position < 0.0f) {
            read_position += static_cast<float>(Voice::string_buffer_capacity);
        }
        const auto first = static_cast<std::size_t>(read_position) % Voice::string_buffer_capacity;
        const auto second = (first + 1) % Voice::string_buffer_capacity;
        const float fraction = read_position - std::floor(read_position);
        const float string_sample = string_buffer[first] +
            ((string_buffer[second] - string_buffer[first]) * fraction);
        const float averaged = 0.5f * (string_sample + voice.string_previous);
        voice.string_previous = string_sample;

        // Picked strings retain their upper harmonics longer than fingered ones,
        // but every pass remains below unity so the waveguide is unconditionally
        // stable. A small frequency compensation keeps bass notes from ringing
        // unrealistically long.
        const float frequency_damping = std::clamp(fundamental_hz / 880.0f, 0.0f, 1.0f);
        const float loop_gain = is_harp
            ? std::clamp(0.99865f + (0.00065f * brightness) - (0.00025f * frequency_damping),
                0.9975f, 0.99955f)
            : std::clamp(0.9968f + (0.00215f * brightness) - (0.00055f * frequency_damping),
                0.994f, 0.99935f);
        string_buffer[voice.string_write_index] = averaged * loop_gain;
        voice.string_write_index = (voice.string_write_index + 1) % Voice::string_buffer_capacity;

        // The string itself radiates little acoustic energy. Three gently
        // damped resonances represent the air/top-plate body modes that give an
        // acoustic guitar its recognizable low-mid bloom.
        const float body_1 = body_mode(
            string_sample, is_harp ? 125.0f : 103.0f, is_harp ? 0.9938f : 0.9952f,
            voice.body_mode_1_y1, voice.body_mode_1_y2);
        const float body_2 = body_mode(
            string_sample, is_harp ? 260.0f : 188.0f, is_harp ? 0.9918f : 0.9934f,
            voice.body_mode_2_y1, voice.body_mode_2_y2);
        const float body_3 = body_mode(
            string_sample, is_harp ? 520.0f : 330.0f, is_harp ? 0.9880f : 0.9905f,
            voice.body_mode_3_y1, voice.body_mode_3_y2);
        const float pick_transient = soft_excitation_noise * std::exp(-age_seconds * 92.0f) *
            (is_harp ? 0.035f : (0.030f + (0.060f * brightness)));
        sample = is_harp
            ? ((0.82f * string_sample) + (0.13f * body_1) + (0.11f * body_2) +
                (0.09f * body_3) + pick_transient)
            : ((0.64f * string_sample) + (0.29f * body_1) + (0.21f * body_2) +
                (0.10f * body_3) + pick_transient);
        sample *= is_harp ? 0.86f : 0.76f;
        break;
    }
    case InstrumentModel::HammeredString: {
        // Stiff piano strings produce stretched partials. Slightly mistuned
        // unisons create the characteristic beating and two-stage decay found
        // above the bass register, while a short broadband pulse is the felt
        // hammer and three resonances stand in for soundboard radiation.
        const float stiffness = 0.000045f + (0.00011f * brightness) +
            (0.00005f * std::clamp(fundamental_hz / 1760.0f, 0.0f, 1.0f));
        const auto stiff_ratio = [&](float harmonic) {
            return harmonic * std::sqrt(1.0f + (stiffness * harmonic * harmonic));
        };
        const float slow_decay = std::exp(-age_seconds * 0.13f);
        const float piano_string = slow_decay * (
            partial(0.9989f, 0.16f) + partial(1.0f, 0.42f) + partial(1.00125f, 0.16f)) +
            partial(stiff_ratio(2.0f), (0.17f + (0.08f * brightness)) * std::exp(-age_seconds * 0.42f)) +
            partial(stiff_ratio(3.0f), (0.10f + (0.08f * brightness)) * std::exp(-age_seconds * 0.78f)) +
            partial(stiff_ratio(4.0f), 0.075f * brightness * std::exp(-age_seconds * 1.35f)) +
            partial(stiff_ratio(6.0f), 0.04f * brightness * std::exp(-age_seconds * 2.4f));
        const float board_1 = body_mode(
            piano_string, 92.0f, 0.9935f, voice.body_mode_1_y1, voice.body_mode_1_y2);
        const float board_2 = body_mode(
            piano_string, 182.0f, 0.9915f, voice.body_mode_2_y1, voice.body_mode_2_y2);
        const float board_3 = body_mode(
            piano_string, 365.0f, 0.9885f, voice.body_mode_3_y1, voice.body_mode_3_y2);
        const float hammer = breath_noise * std::exp(-age_seconds * (82.0f - (20.0f * brightness))) *
            (0.045f + (0.10f * voice.velocity));
        sample = (0.74f * piano_string) + (0.14f * board_1) + (0.10f * board_2) +
            (0.07f * board_3) + hammer;
        break;
    }
    case InstrumentModel::Flute: {
        // A flute is an air-jet oscillator coupled to an open bore. The low
        // register is fundamental-heavy; higher harmonics bloom with the jet,
        // and filtered turbulence remains audible around the tone.
        const float jet_rise = 1.0f - std::exp(-age_seconds * 21.0f);
        const float jet_warp = 0.007f * (0.35f + brightness) * static_cast<float>(
            std::sin(phase * 4.0f * static_cast<float>(pi)));
        const float warped_fundamental = 0.76f * static_cast<float>(
            std::sin((phase + jet_warp) * 2.0f * static_cast<float>(pi)));
        const float air_level = 0.030f + (0.18f * patch_.oscillator.noise_mix);
        const float sustained_air = breath_noise * air_level *
            (0.74f + (0.26f * std::abs(static_cast<float>(std::sin(phase * 2.0f * pi)))));
        const float attack_air = breath_noise * std::exp(-age_seconds * 16.0f) *
            (0.045f + (0.16f * patch_.oscillator.noise_mix));
        sample = warped_fundamental +
            partial(2.0f, jet_rise * (0.055f + (0.085f * brightness))) +
            partial(3.0f, jet_rise * (0.014f + (0.030f * brightness))) +
            partial(4.0f, jet_rise * 0.010f * brightness) + sustained_air + attack_air;
        sample *= 0.90f;
        break;
    }
    case InstrumentModel::Brass: {
        // Lip-reed oscillation begins round and becomes progressively richer as
        // pressure builds. Soft saturation approximates the nonlinear lip valve;
        // the harmonic series represents the bore and flared-bell resonances.
        const float pressure = 0.20f + (0.80f * (1.0f - std::exp(-age_seconds * 30.0f)));
        const float edge = pressure * (0.42f + (0.78f * brightness));
        float lip_buzz = partial(1.0f, 0.50f);
        for (int harmonic = 2; harmonic <= 14; ++harmonic) {
            const float frequency = fundamental_hz * static_cast<float>(harmonic);
            const float mouthpiece = 1.0f /
                (1.0f + std::pow((frequency - 950.0f) / 780.0f, 2.0f));
            const float bell = 1.0f /
                (1.0f + std::pow((frequency - 2450.0f) / 1700.0f, 2.0f));
            const float rolloff = 1.0f / std::pow(static_cast<float>(harmonic), 0.82f);
            const float formant = 0.56f + (0.72f * mouthpiece) + (0.58f * bell);
            lip_buzz += partial(static_cast<float>(harmonic),
                0.34f * edge * rolloff * formant);
        }
        const float lip_valve = std::tanh(
            lip_buzz * (1.42f + (0.52f * voice.velocity) + (0.38f * brightness)));
        const float mouthpiece_attack = soft_excitation_noise *
            std::exp(-age_seconds * 48.0f) * (0.025f + (0.035f * voice.velocity));
        sample = (lip_valve * 0.78f) + mouthpiece_attack +
            (breath_noise * (0.004f + (0.022f * patch_.oscillator.noise_mix)));
        break;
    }
    case InstrumentModel::Reed: {
        // Bassoon uses a double reed and conical bore, so both odd and even
        // harmonics are present. Broad bore/formant peaks around the low-mid and
        // nasal registers keep it woody instead of resembling a filtered saw.
        const float reed_rise = 1.0f - std::exp(-age_seconds * 52.0f);
        float reed_tone = 0.0f;
        for (int harmonic = 1; harmonic <= 11; ++harmonic) {
            const float frequency = fundamental_hz * static_cast<float>(harmonic);
            const float wood_formant = 1.0f / (1.0f + std::pow((frequency - 480.0f) / 330.0f, 2.0f));
            const float nasal_formant = 1.0f / (1.0f + std::pow((frequency - 1180.0f) / 460.0f, 2.0f));
            const float reed_formant = 1.0f / (1.0f + std::pow((frequency - 2050.0f) / 760.0f, 2.0f));
            const float rolloff = 1.0f / std::pow(static_cast<float>(harmonic), 1.02f);
            const float even_reed_gain = harmonic % 2 == 0 ? 1.12f : 0.94f;
            const float formant_gain = 0.30f + (0.78f * wood_formant) +
                (0.82f * nasal_formant) + (0.34f * reed_formant);
            reed_tone += partial(static_cast<float>(harmonic),
                rolloff * formant_gain * even_reed_gain * 0.34f);
        }
        const float reed_source = std::tanh(reed_tone * (1.25f + (0.42f * brightness)));
        const float wood_1 = body_mode(
            reed_source, 285.0f, 0.982f, voice.body_mode_1_y1, voice.body_mode_1_y2);
        const float wood_2 = body_mode(
            reed_source, 540.0f, 0.976f, voice.body_mode_2_y1, voice.body_mode_2_y2);
        const float nasal_body = body_mode(
            reed_source, 1180.0f, 0.968f, voice.body_mode_3_y1, voice.body_mode_3_y2);
        const float reed_attack = soft_excitation_noise * std::exp(-age_seconds * 58.0f) * 0.045f;
        sample = ((reed_source * 0.55f) + (wood_1 * 0.18f) + (wood_2 * 0.13f) +
            (nasal_body * 0.08f)) * reed_rise + reed_attack +
            (breath_noise * (0.004f + (0.035f * patch_.oscillator.noise_mix)));
        break;
    }
    case InstrumentModel::Mallet: {
        // Undercut vibraphone bars are deliberately tuned near 1:4:10:16.
        // Higher bending modes die faster, while the resonator tube reinforces
        // a very slightly detuned fundamental and the motorized disks are handled
        // by the preset's tremolo stage.
        const float fundamental_decay = std::exp(-age_seconds * 0.16f);
        const float strike = soft_excitation_noise * std::exp(-age_seconds * 74.0f);
        const float bar = partial(1.0f, 0.56f * fundamental_decay) +
            partial(0.9975f, 0.13f * fundamental_decay) +
            partial(4.0f, (0.12f + (0.075f * brightness)) * std::exp(-age_seconds * 0.58f)) +
            partial(10.0f, 0.060f * brightness * std::exp(-age_seconds * 1.75f)) +
            partial(16.0f, 0.024f * brightness * std::exp(-age_seconds * 3.0f));
        const float wood_1 = body_mode(
            strike, 220.0f, 0.976f, voice.body_mode_1_y1, voice.body_mode_1_y2);
        const float wood_2 = body_mode(
            strike, 460.0f, 0.968f, voice.body_mode_2_y1, voice.body_mode_2_y2);
        sample = bar + (strike * 0.11f) + (wood_1 * 0.10f) + (wood_2 * 0.07f);
        break;
    }
    case InstrumentModel::ElectricPiano: {
        // Rhodes-like tine and tone bar form a coupled resonator. The magnetic
        // pickup adds mild level-dependent nonlinearity, making harder notes
        // bark while the high bell modes disappear faster than the fundamental.
        const float tone_bar = partial(0.9992f, 0.18f * std::exp(-age_seconds * 0.11f));
        const float tine = partial(1.0f, 0.58f * std::exp(-age_seconds * 0.15f)) +
            partial(2.01f, (0.14f + (0.13f * brightness)) * std::exp(-age_seconds * 0.62f)) +
            partial(3.96f, 0.105f * brightness * std::exp(-age_seconds * 1.55f)) +
            partial(6.12f, 0.052f * brightness * std::exp(-age_seconds * 2.8f));
        const float pickup = std::tanh((tine + tone_bar) * (1.15f + (0.55f * voice.velocity)));
        sample = pickup * 0.78f + breath_noise * std::exp(-age_seconds * 105.0f) * 0.028f;
        break;
    }
    case InstrumentModel::Tonewheel: {
        // A classic nine-drawbar registration uses pitches 16', 5 1/3', 8',
        // 4', 2 2/3', 2', 1 3/5', 1 1/3', and 1'. Tonewheels themselves are
        // near-sinusoidal; a brief contact click and low leakage add machinery.
        const float registration = partial(0.5f, 0.20f) + partial(1.5f, 0.14f) +
            partial(1.0f, 0.40f) + partial(2.0f, 0.14f + (0.04f * brightness)) +
            partial(3.0f, 0.08f + (0.04f * brightness)) + partial(4.0f, 0.055f * brightness) +
            partial(5.0f, 0.034f * brightness) + partial(6.0f, 0.028f * brightness) +
            partial(8.0f, 0.022f * brightness);
        const float key_click = breath_noise * std::exp(-age_seconds * 125.0f) * 0.035f;
        sample = registration + key_click + partial(0.503f, 0.006f);
        break;
    }
    case InstrumentModel::Generic: {
        switch (patch_.oscillator.waveform) {
        case Waveform::Sine:
            sample = static_cast<float>(std::sin(voice.phase * 2.0 * pi));
            break;
        case Waveform::Saw:
            sample = static_cast<float>((2.0 * voice.phase) - 1.0);
            sample -= poly_blep(static_cast<float>(voice.phase), static_cast<float>(voice.phase_increment));
            break;
        case Waveform::Triangle:
            sample = static_cast<float>((2.0 * std::abs((2.0 * voice.phase) - 1.0)) - 1.0);
            break;
        case Waveform::Square: {
            const float square_phase = static_cast<float>(voice.phase);
            const float increment = static_cast<float>(voice.phase_increment);
            sample = square_phase < 0.5f ? 1.0f : -1.0f;
            sample += poly_blep(square_phase, increment);
            sample -= poly_blep(std::fmod(square_phase + 0.5f, 1.0f), increment);
            break;
        }
        }
        break;
    }
    }

    if (patch_.oscillator.instrument_model == InstrumentModel::Generic) {
        const float harmonic = (0.72f * static_cast<float>(std::sin(voice.phase * 4.0 * pi))) +
            (0.28f * static_cast<float>(std::sin(voice.phase * 6.0 * pi)));
        const float harmonic_mix = std::clamp(patch_.oscillator.harmonic_mix + timbre_modulation, 0.0f, 1.0f);
        sample = (sample * (1.0f - harmonic_mix)) + (harmonic * harmonic_mix);
    } else if (std::abs(timbre_modulation) > 0.0001f) {
        sample *= 1.0f + (0.16f * timbre_modulation);
    }
    // Modeled instruments create noise only in their physical excitation
    // (pick, hammer, breath, reed, or key contact). Continuous noise belongs to
    // the intentionally generic oscillator alone.
    if (patch_.oscillator.instrument_model == InstrumentModel::Generic) {
        sample = (sample * (1.0f - patch_.oscillator.noise_mix)) +
            (breath_noise * 1.65f * patch_.oscillator.noise_mix);
    }
    sample = (sample * patch_.synth_level) + render_sample_layers(voice);

    voice.phase += voice.phase_increment;
    ++voice.samples_since_start;
    if (voice.phase >= 1.0) {
        voice.phase -= 1.0;
    }
    if (patch_.lfo.retrigger) {
        voice.lfo_phase += patch_.lfo.rate_hz / sample_rate_;
        if (voice.lfo_phase >= 1.0) {
            voice.lfo_phase -= std::floor(voice.lfo_phase);
            voice.noise_state = (voice.noise_state * 1664525u) + 1013904223u;
            voice.lfo_random =
                (static_cast<float>((voice.noise_state >> 8u) & 0x00FFFFFFu) / 8388607.5f) - 1.0f;
        }
    }
    if (patch_.lfo2.retrigger) {
        voice.lfo2_phase += patch_.lfo2.rate_hz / sample_rate_;
        if (voice.lfo2_phase >= 1.0) {
            voice.lfo2_phase -= std::floor(voice.lfo2_phase);
            voice.noise_state = (voice.noise_state * 1664525u) + 1013904223u;
            voice.lfo2_random =
                (static_cast<float>((voice.noise_state >> 8u) & 0x00FFFFFFu) / 8388607.5f) - 1.0f;
        }
    }

    const float envelope_octaves = patch_.filter.envelope_amount * 4.0f * (filter_envelope - 1.0f);
    const float cutoff = patch_.filter.cutoff_hz * std::pow(2.0f, envelope_octaves + filter_octaves);
    const float rendered = process_voice_filter(voice, sample, cutoff) * envelope *
        amplitude_gain * voice.velocity * voice.morph_gain;
    return apply_retrigger_tail(voice, rendered);
}

float SynthEngine::next_envelope(Voice& voice) noexcept {
    switch (voice.stage) {
    case EnvelopeStage::Idle:
        return 0.0f;
    case EnvelopeStage::Attack:
        voice.envelope_level += 1.0f / static_cast<float>(std::max(1.0, patch_.envelope.attack_seconds * sample_rate_));
        if (voice.envelope_level >= 1.0f) {
            voice.envelope_level = 1.0f;
            voice.stage = EnvelopeStage::Decay;
        }
        break;
    case EnvelopeStage::Decay:
        voice.envelope_level -= (1.0f - patch_.envelope.sustain_level) /
            static_cast<float>(std::max(1.0, patch_.envelope.decay_seconds * sample_rate_));
        if (voice.envelope_level <= patch_.envelope.sustain_level) {
            voice.envelope_level = patch_.envelope.sustain_level;
            voice.stage = EnvelopeStage::Sustain;
        }
        break;
    case EnvelopeStage::Sustain:
        voice.envelope_level = patch_.envelope.sustain_level;
        break;
    case EnvelopeStage::Release:
        voice.envelope_level -= voice.release_step;
        if (voice.envelope_level <= 0.00001f) {
            voice.envelope_level = 0.0f;
            voice.hold_count = 0;
            voice.stage = EnvelopeStage::Idle;
        }
        break;
    }
    return voice.envelope_level;
}

float SynthEngine::next_filter_envelope(Voice& voice) noexcept {
    const auto& settings = patch_.filter_envelope;
    switch (voice.filter_stage) {
    case EnvelopeStage::Idle:
        return 0.0f;
    case EnvelopeStage::Attack:
        voice.filter_envelope_level += 1.0f /
            static_cast<float>(std::max(1.0, settings.attack_seconds * sample_rate_));
        if (voice.filter_envelope_level >= 1.0f) {
            voice.filter_envelope_level = 1.0f;
            voice.filter_stage = EnvelopeStage::Decay;
        }
        break;
    case EnvelopeStage::Decay:
        voice.filter_envelope_level -= (1.0f - settings.sustain_level) /
            static_cast<float>(std::max(1.0, settings.decay_seconds * sample_rate_));
        if (voice.filter_envelope_level <= settings.sustain_level) {
            voice.filter_envelope_level = settings.sustain_level;
            voice.filter_stage = EnvelopeStage::Sustain;
        }
        break;
    case EnvelopeStage::Sustain:
        voice.filter_envelope_level = settings.sustain_level;
        break;
    case EnvelopeStage::Release:
        voice.filter_envelope_level -= voice.filter_release_step;
        if (voice.filter_envelope_level <= 0.00001f) {
            voice.filter_envelope_level = 0.0f;
            voice.filter_stage = EnvelopeStage::Idle;
        }
        break;
    }
    return voice.filter_envelope_level;
}

float SynthEngine::process_voice_filter(Voice& voice, float input, float cutoff_hz) noexcept {
    const float safe_cutoff = std::clamp(cutoff_hz, 20.0f, static_cast<float>(sample_rate_ * 0.42));
    const float g = std::tan(static_cast<float>(pi) * safe_cutoff / static_cast<float>(sample_rate_));
    const float k = 2.0f - (1.9f * patch_.filter.resonance);
    const float a1 = 1.0f / (1.0f + (g * (g + k)));
    const float a2 = g * a1;
    const float a3 = g * a2;
    const float v3 = input - voice.filter_ic2;
    const float v1 = (a1 * voice.filter_ic1) + (a2 * v3);
    const float v2 = voice.filter_ic2 + (a2 * voice.filter_ic1) + (a3 * v3);
    voice.filter_ic1 = (2.0f * v1) - voice.filter_ic1;
    voice.filter_ic2 = (2.0f * v2) - voice.filter_ic2;
    switch (patch_.filter.mode) {
    case FilterMode::LowPass:
        return v2;
    case FilterMode::HighPass:
        return input - (k * v1) - v2;
    case FilterMode::BandPass:
        return v1;
    }
    return v2;
}

void SynthEngine::process_effects(float input, float& left, float& right) noexcept {
    auto& state = *effects_;
    const auto read_fractional = [](const auto& buffer, std::size_t write_index, float delay_samples) {
        const float capacity = static_cast<float>(buffer.size());
        float read_position = static_cast<float>(write_index) - delay_samples;
        while (read_position < 0.0f) {
            read_position += capacity;
        }
        const auto first = static_cast<std::size_t>(read_position) % buffer.size();
        const auto second = (first + 1) % buffer.size();
        const float fraction = read_position - std::floor(read_position);
        return buffer[first] + ((buffer[second] - buffer[first]) * fraction);
    };

    // CHARACTER: musical drive, three-band tone shaping, compression and
    // sample-rate/bit reduction. All state is fixed-size and callback-safe.
    if (patch_.effects.drive > 0.0001f) {
        const float gain = 1.0f + (patch_.effects.drive * 9.0f);
        input = std::tanh(input * gain) / std::tanh(gain);
    }
    const auto& eq = patch_.effects;
    const bool eq_changed = state.cached_eq_sample_rate != sample_rate_ ||
        state.cached_eq_low_db != eq.eq_low_db || state.cached_eq_mid_db != eq.eq_mid_db ||
        state.cached_eq_high_db != eq.eq_high_db || state.cached_eq_low_hz != eq.eq_low_hz ||
        state.cached_eq_mid_hz != eq.eq_mid_hz || state.cached_eq_high_hz != eq.eq_high_hz;
    if (eq_changed) {
        const auto safe_frequency = [this](float frequency) {
            return std::clamp(frequency, 20.0f, static_cast<float>(sample_rate_ * 0.45));
        };
        const auto configure_shelf = [this, &safe_frequency](
                EffectsState::Biquad& biquad, float frequency, float gain_db, bool high_shelf) {
            const float amplitude = std::pow(10.0f, gain_db / 40.0f);
            const float omega = 2.0f * static_cast<float>(pi) * safe_frequency(frequency) /
                static_cast<float>(sample_rate_);
            const float cosine = std::cos(omega);
            const float alpha = std::sin(omega) * std::sqrt(2.0f) * 0.5f;
            const float beta = 2.0f * std::sqrt(amplitude) * alpha;
            const float ap1 = amplitude + 1.0f;
            const float am1 = amplitude - 1.0f;
            if (high_shelf) {
                biquad.set(
                    amplitude * (ap1 + (am1 * cosine) + beta),
                    -2.0f * amplitude * (am1 + (ap1 * cosine)),
                    amplitude * (ap1 + (am1 * cosine) - beta),
                    ap1 - (am1 * cosine) + beta,
                    2.0f * (am1 - (ap1 * cosine)),
                    ap1 - (am1 * cosine) - beta);
            } else {
                biquad.set(
                    amplitude * (ap1 - (am1 * cosine) + beta),
                    2.0f * amplitude * (am1 - (ap1 * cosine)),
                    amplitude * (ap1 - (am1 * cosine) - beta),
                    ap1 + (am1 * cosine) + beta,
                    -2.0f * (am1 + (ap1 * cosine)),
                    ap1 + (am1 * cosine) - beta);
            }
        };
        const auto configure_peak = [this, &safe_frequency](
                EffectsState::Biquad& biquad, float frequency, float gain_db) {
            constexpr float q = 0.82f;
            const float amplitude = std::pow(10.0f, gain_db / 40.0f);
            const float omega = 2.0f * static_cast<float>(pi) * safe_frequency(frequency) /
                static_cast<float>(sample_rate_);
            const float cosine = std::cos(omega);
            const float alpha = std::sin(omega) / (2.0f * q);
            biquad.set(
                1.0f + (alpha * amplitude), -2.0f * cosine, 1.0f - (alpha * amplitude),
                1.0f + (alpha / amplitude), -2.0f * cosine, 1.0f - (alpha / amplitude));
        };
        configure_shelf(state.eq_low, eq.eq_low_hz, eq.eq_low_db, false);
        configure_peak(state.eq_mid, eq.eq_mid_hz, eq.eq_mid_db);
        configure_shelf(state.eq_high, eq.eq_high_hz, eq.eq_high_db, true);
        state.cached_eq_low_db = eq.eq_low_db;
        state.cached_eq_mid_db = eq.eq_mid_db;
        state.cached_eq_high_db = eq.eq_high_db;
        state.cached_eq_low_hz = eq.eq_low_hz;
        state.cached_eq_mid_hz = eq.eq_mid_hz;
        state.cached_eq_high_hz = eq.eq_high_hz;
        state.cached_eq_sample_rate = sample_rate_;
    }
    input = state.eq_high.process(state.eq_mid.process(state.eq_low.process(input)));

    if (patch_.effects.compressor > 0.0001f) {
        const float dry = input;
        const float input_db = 20.0f * std::log10(std::max(std::abs(input), 0.000000001f));
        const float over_db = input_db - patch_.effects.compressor_threshold_db;
        const float slope = (1.0f / patch_.effects.compressor_ratio) - 1.0f;
        const float knee_db = patch_.effects.compressor_knee_db;
        float reduction_db = 0.0f;
        if (knee_db > 0.0001f && over_db > (-0.5f * knee_db) && over_db < (0.5f * knee_db)) {
            const float knee_position = over_db + (0.5f * knee_db);
            reduction_db = slope * knee_position * knee_position / (2.0f * knee_db);
        } else if (over_db >= (0.5f * knee_db)) {
            reduction_db = slope * over_db;
        }
        const float target_gain = std::pow(10.0f, reduction_db / 20.0f);
        const float time_seconds = target_gain < state.compressor_gain
            ? patch_.effects.compressor_attack_seconds
            : patch_.effects.compressor_release_seconds;
        const float smoothing = std::exp(-1.0f / static_cast<float>(
            std::max(0.0001, static_cast<double>(time_seconds)) * sample_rate_));
        state.compressor_gain = (smoothing * state.compressor_gain) + ((1.0f - smoothing) * target_gain);
        const float makeup_gain = std::pow(10.0f, patch_.effects.compressor_makeup_db / 20.0f);
        const float wet = input * state.compressor_gain * makeup_gain;
        input = dry + ((wet - dry) * patch_.effects.compressor);
    } else {
        state.compressor_gain += (1.0f - state.compressor_gain) * 0.001f;
    }
    if (patch_.effects.bitcrusher > 0.0001f) {
        const auto hold_samples = static_cast<std::size_t>(1 + std::lround(patch_.effects.bitcrusher * 15.0f));
        if (state.crusher_counter == 0) {
            const float bits = 16.0f - (patch_.effects.bitcrusher * 11.0f);
            const float levels = std::pow(2.0f, bits);
            state.crusher_hold = std::round(input * levels) / levels;
        }
        input = state.crusher_hold;
        state.crusher_counter = (state.crusher_counter + 1) % hold_samples;
    } else {
        state.crusher_counter = 0;
        state.crusher_hold = input;
    }

    // MOTION: a six-stage all-pass phaser and feedback-capable modulated delay flanger.
    if (patch_.effects.phaser_mix > 0.0001f) {
        const float modulation = static_cast<float>(std::sin(state.phaser_phase * 2.0 * pi));
        const float sweep_octaves = patch_.effects.phaser_depth * 2.5f;
        const float frequency = std::clamp(
            patch_.effects.phaser_center_hz * std::pow(2.0f, modulation * sweep_octaves),
            20.0f, static_cast<float>(sample_rate_ * 0.42));
        const float tangent = std::tan(static_cast<float>(pi) * frequency / static_cast<float>(sample_rate_));
        const float coefficient = (1.0f - tangent) / (1.0f + tangent);
        float phased = input + (state.phaser_feedback_sample * patch_.effects.phaser_feedback);
        for (std::size_t stage = 0; stage < state.phaser_x.size(); ++stage) {
            const float output = (-coefficient * phased) + state.phaser_x[stage] +
                (coefficient * state.phaser_y[stage]);
            state.phaser_x[stage] = phased;
            state.phaser_y[stage] = output;
            phased = output;
        }
        state.phaser_feedback_sample = std::clamp(phased, -2.0f, 2.0f);
        input += (phased - input) * patch_.effects.phaser_mix;
        state.phaser_phase += patch_.effects.phaser_rate_hz / sample_rate_;
        if (state.phaser_phase >= 1.0) state.phaser_phase -= 1.0;
    }
    if (patch_.effects.flanger_mix > 0.0001f) {
        const float modulation = static_cast<float>(std::sin(state.flanger_phase * 2.0 * pi));
        const float sweep_ms = std::min(patch_.effects.flanger_delay_ms * 0.9f, 8.0f) *
            patch_.effects.flanger_depth;
        const float delay_ms = std::max(0.1f, patch_.effects.flanger_delay_ms + (modulation * sweep_ms));
        const float delay_samples = static_cast<float>(sample_rate_) * delay_ms * 0.001f;
        const float flanged = read_fractional(state.flanger, state.flanger_index, delay_samples);
        state.flanger[state.flanger_index] = std::tanh(
            input + (flanged * patch_.effects.flanger_feedback));
        input += (flanged - input) * patch_.effects.flanger_mix;
        state.flanger_phase += patch_.effects.flanger_rate_hz / sample_rate_;
        if (state.flanger_phase >= 1.0) state.flanger_phase -= 1.0;
    } else {
        state.flanger[state.flanger_index] = input;
    }
    state.flanger_index = (state.flanger_index + 1) % EffectsState::flanger_capacity;
    if (patch_.effects.tape_wobble > 0.0001f) {
        const float wobble = static_cast<float>(std::sin(state.tape_phase * 2.0 * pi));
        input *= 1.0f + (wobble * 0.025f * patch_.effects.tape_wobble);
        input = std::tanh(input * (1.0f + patch_.effects.tape_wobble * 0.8f));
        state.tape_phase += (0.18 + (0.11 * std::sin(state.tape_phase * 0.17))) / sample_rate_;
        if (state.tape_phase >= 1.0) state.tape_phase -= 1.0;
    }

    const float tremolo_lfo = 0.5f + (0.5f * static_cast<float>(std::sin(state.tremolo_phase * 2.0 * pi)));
    const float tremolo_gain = 1.0f - (patch_.effects.tremolo_depth * tremolo_lfo);
    input *= tremolo_gain;
    state.tremolo_phase += patch_.effects.tremolo_rate_hz / sample_rate_;
    if (state.tremolo_phase >= 1.0) {
        state.tremolo_phase -= 1.0;
    }

    state.chorus[state.chorus_index] = input;
    const float chorus_lfo_left = static_cast<float>(std::sin(state.chorus_phase * 2.0 * pi));
    const float chorus_lfo_right = static_cast<float>(std::sin((state.chorus_phase + 0.25) * 2.0 * pi));
    const float chorus_base_samples = static_cast<float>(sample_rate_ * 0.014);
    const float chorus_depth_samples = static_cast<float>(sample_rate_ * patch_.effects.chorus_depth_ms * 0.001);
    const float wet_chorus_left = read_fractional(
        state.chorus,
        state.chorus_index,
        chorus_base_samples + (chorus_depth_samples * chorus_lfo_left));
    const float wet_chorus_right = read_fractional(
        state.chorus,
        state.chorus_index,
        chorus_base_samples + (chorus_depth_samples * chorus_lfo_right));
    state.chorus_index = (state.chorus_index + 1) % EffectsState::chorus_capacity;
    state.chorus_phase += patch_.effects.chorus_rate_hz / sample_rate_;
    if (state.chorus_phase >= 1.0) {
        state.chorus_phase -= 1.0;
    }
    left = input + ((wet_chorus_left - input) * patch_.effects.chorus_mix);
    right = input + ((wet_chorus_right - input) * patch_.effects.chorus_mix);

    const auto delay_samples = static_cast<std::size_t>(std::clamp(
        patch_.effects.delay_seconds * static_cast<float>(sample_rate_),
        1.0f,
        static_cast<float>(EffectsState::delay_capacity - 1)));
    const auto delay_read = (state.delay_index + EffectsState::delay_capacity - delay_samples) %
        EffectsState::delay_capacity;
    const float delayed_left = state.delay_left[delay_read];
    const float delayed_right = state.delay_right[delay_read];
    state.delay_left[state.delay_index] = bound_effect_feedback(
        left + (delayed_right * patch_.effects.delay_feedback));
    state.delay_right[state.delay_index] = bound_effect_feedback(
        right + (delayed_left * patch_.effects.delay_feedback));
    state.delay_index = (state.delay_index + 1) % EffectsState::delay_capacity;
    left = left + ((delayed_left - left) * patch_.effects.delay_mix);
    right = right + ((delayed_right - right) * patch_.effects.delay_mix);

    constexpr std::array<int, 4> base_comb_lengths{1557, 1617, 1491, 1422};
    const float dry_reverb_input = (left + right) * 0.5f;
    state.reverb_pre_delay[state.reverb_pre_delay_index] = dry_reverb_input;
    const float pre_delay_samples = std::clamp(
        patch_.effects.reverb_pre_delay_ms * static_cast<float>(sample_rate_) * 0.001f,
        0.0f,
        static_cast<float>(EffectsState::reverb_pre_delay_capacity - 2));
    const auto read_reverb_delay = [&](float extra_delay_seconds) {
        const float total_delay = std::clamp(
            pre_delay_samples + (extra_delay_seconds * static_cast<float>(sample_rate_)),
            0.0f,
            static_cast<float>(EffectsState::reverb_pre_delay_capacity - 2));
        return read_fractional(
            state.reverb_pre_delay, state.reverb_pre_delay_index, total_delay);
    };
    const float pre_delayed = read_reverb_delay(0.0f);

    // Band-limit only the wet path. Low Cut removes rumble with a one-pole
    // high-pass; Hi Cut softens the input before it can circulate in feedback.
    const float high_cut_coefficient = std::exp(
        -2.0f * static_cast<float>(pi) * patch_.effects.reverb_high_cut_hz /
        static_cast<float>(sample_rate_));
    state.reverb_high_cut_state =
        ((1.0f - high_cut_coefficient) * pre_delayed) +
        (high_cut_coefficient * state.reverb_high_cut_state);
    const float low_cut_coefficient = std::exp(
        -2.0f * static_cast<float>(pi) * patch_.effects.reverb_low_cut_hz /
        static_cast<float>(sample_rate_));
    state.reverb_low_cut_state =
        ((1.0f - low_cut_coefficient) * state.reverb_high_cut_state) +
        (low_cut_coefficient * state.reverb_low_cut_state);
    const float reverb_input = state.reverb_high_cut_state - state.reverb_low_cut_state;

    // Uneven taps avoid a metallic repeated echo and provide a distinct early
    // reflection field before the diffuse late tail develops.
    const float early_left =
        (read_reverb_delay(0.007f) * 0.52f) +
        (read_reverb_delay(0.019f) * 0.31f) -
        (read_reverb_delay(0.037f) * 0.17f);
    const float early_right =
        (read_reverb_delay(0.011f) * 0.48f) -
        (read_reverb_delay(0.023f) * 0.29f) +
        (read_reverb_delay(0.043f) * 0.19f);
    state.reverb_pre_delay_index =
        (state.reverb_pre_delay_index + 1) % EffectsState::reverb_pre_delay_capacity;

    float type_scale = 0.72f;
    float wet_gain = 0.48f;
    switch (patch_.effects.reverb_type) {
    case ReverbType::Room:
        break;
    case ReverbType::Hall:
        type_scale = 1.08f;
        wet_gain = 0.44f;
        break;
    case ReverbType::Ambient:
        type_scale = 1.42f;
        wet_gain = 0.39f;
        break;
    }
    const float size_scale = type_scale * (0.82f + (patch_.effects.reverb_size * 0.36f));
    const float decay_seconds = patch_.effects.reverb_decay_ms * 0.001f;
    std::array<float, 4> comb_output{};
    for (std::size_t comb = 0; comb < base_comb_lengths.size(); ++comb) {
        const auto length = static_cast<std::size_t>(std::clamp(
            static_cast<float>(base_comb_lengths[comb]) * static_cast<float>(sample_rate_ / 44100.0) * size_scale,
            16.0f,
            static_cast<float>(EffectsState::reverb_capacity - 1)));
        if (state.reverb_index[comb] >= length) {
            state.reverb_index[comb] = 0;
        }
        const float delayed = state.reverb[comb][state.reverb_index[comb]];
        state.reverb_damped[comb] = (delayed * (1.0f - patch_.effects.reverb_damping)) +
            (state.reverb_damped[comb] * patch_.effects.reverb_damping);
        // RT60: feedback reaches -60 dB after the selected decay duration.
        // Deriving it from each comb's actual length keeps Decay meaningful
        // when Size, room type, or device sample rate changes.
        const float comb_seconds = static_cast<float>(length) / static_cast<float>(sample_rate_);
        const float feedback = std::clamp(
            std::pow(0.001f, comb_seconds / decay_seconds), 0.05f, 0.985f);
        state.reverb[comb][state.reverb_index[comb]] = bound_effect_feedback(
            reverb_input + (state.reverb_damped[comb] * feedback));
        comb_output[comb] = delayed;
        state.reverb_index[comb] = (state.reverb_index[comb] + 1) % length;
    }
    const float late_left =
        (comb_output[0] + comb_output[2] - (0.35f * comb_output[1])) * wet_gain;
    const float late_right =
        (comb_output[1] + comb_output[3] - (0.35f * comb_output[0])) * wet_gain;
    float reverb_left = patch_.effects.reverb_late_reflections
        ? late_left + (early_left * 0.18f)
        : early_left + (late_left * 0.24f);
    float reverb_right = patch_.effects.reverb_late_reflections
        ? late_right + (early_right * 0.18f)
        : early_right + (late_right * 0.24f);

    // Tone is a musical tilt around roughly 1.2 kHz after the explicit wet
    // band limits. Dark values reduce the high band; bright values gently
    // reduce lows and lift detail without destabilizing the feedback network.
    const float tone_coefficient = std::exp(
        -2.0f * static_cast<float>(pi) * 1200.0f / static_cast<float>(sample_rate_));
    state.reverb_tone_low_left =
        ((1.0f - tone_coefficient) * reverb_left) +
        (tone_coefficient * state.reverb_tone_low_left);
    state.reverb_tone_low_right =
        ((1.0f - tone_coefficient) * reverb_right) +
        (tone_coefficient * state.reverb_tone_low_right);
    const float tone = (patch_.effects.reverb_tone * 2.0f) - 1.0f;
    const auto apply_tone = [tone](float wet, float low) {
        const float high = wet - low;
        if (tone < 0.0f) {
            return low + (high * (1.0f + tone));
        }
        return (low * (1.0f - (tone * 0.45f))) + (high * (1.0f + (tone * 0.35f)));
    };
    const float reverb_gain = std::pow(10.0f, patch_.effects.reverb_gain_db / 20.0f);
    reverb_left = apply_tone(reverb_left, state.reverb_tone_low_left) * reverb_gain;
    reverb_right = apply_tone(reverb_right, state.reverb_tone_low_right) * reverb_gain;
    left += (reverb_left - left) * patch_.effects.reverb_mix;
    right += (reverb_right - right) * patch_.effects.reverb_mix;
    const float mid_side_mid = (left + right) * 0.5f;
    const float mid_side_side = (left - right) * 0.5f * patch_.effects.stereo_width;
    left = mid_side_mid + mid_side_side;
    right = mid_side_mid - mid_side_side;
}

double SynthEngine::midi_note_frequency(std::uint8_t note) noexcept {
    return 440.0 * std::pow(2.0, (static_cast<double>(note) - 69.0) / 12.0);
}

float SynthEngine::poly_blep(float phase, float phase_increment) noexcept {
    if (phase < phase_increment) {
        const float x = phase / phase_increment;
        return x + x - (x * x) - 1.0f;
    }
    if (phase > 1.0f - phase_increment) {
        const float x = (phase - 1.0f) / phase_increment;
        return (x * x) + x + x + 1.0f;
    }
    return 0.0f;
}

} // namespace chord_lover
