#!/usr/bin/env python3
"""
Clean-room physical-modeling synthesizer for DDalGGak mechanical switch sounds.

Generates 100% original, deterministic 44.1 kHz mono audio assets with zero
third-party recordings:
  - Native WAV (16-bit PCM): Sources/DDalGGakMac/Resources/Sounds/<profile>/<take>.wav
    (also embedded directly into the Windows build)

Acoustic model (per keystroke):
  - Multi-event asymmetric Hertzian contact pulses + short colored noise bursts
    (strictly avoiding bare low-frequency sine decays / TR-808 kick artifacts)
  - Parallel Audio EQ Cookbook modal resonator bank (plate/housing/keycap modes)
  - Cascaded Butterworth high-pass filter cutting sub-150 Hz rumble
  - Early desk/case micro-reflections, subtle stabilizer wire tick (large keys),
    low-level rebound settling, DC removal, cosine fade-out, and -1.2 dBFS peak norm

Usage:
  python3 Scripts/prepare_sound_assets.py               # generate + verify
  python3 Scripts/prepare_sound_assets.py --verify-only # verify existing assets
"""

from __future__ import annotations

import argparse
import hashlib
import math
import os
import sys
import wave
from dataclasses import dataclass
from typing import List, Tuple

import numpy as np

SAMPLE_RATE = 44_100
STANDARD_VARIANTS = 6
TARGET_PEAK = 10.0 ** (-1.2 / 20.0)  # -1.2 dBFS (~0.871 linear)
PROFILE_ORDER = ("blue", "brown", "red", "thock")

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(SCRIPT_DIR)
NATIVE_SOUNDS_DIR = os.path.join(REPO_ROOT, "Sources", "DDalGGakMac", "Resources", "Sounds")


@dataclass(frozen=True)
class ProfileSpec:
    duration_ms: float
    hpf_hz: float
    lpf_hz: float
    high_shelf_hz: float
    high_shelf_db: float
    pulse_rise_ms: float
    pulse_decay_ms: float
    noise_decay_ms: float
    noise_mix: float
    # (freq_hz, q, gain)
    body_modes: Tuple[Tuple[float, float, float], ...]
    # Actuation micro-event before bottom-out (click bar / tactile leaf)
    has_actuation: bool
    actuation_delay_ms: float
    actuation_gain: float
    actuation_pulse_ms: float
    actuation_bounce_ms: float
    actuation_modes: Tuple[Tuple[float, float, float], ...]
    # Subtle chassis warmth (always >= 230 Hz, broad Q)
    chassis_hz: float
    chassis_q: float
    chassis_gain: float
    # Subtle rebound tick at end of stroke
    rebound_delay_ms: float
    rebound_gain: float
    # Soft tanh saturation for polymer impact punch
    drive: float


PROFILES: dict[str, ProfileSpec] = {
    "blue": ProfileSpec(
        duration_ms=140.0,
        hpf_hz=185.0,
        lpf_hz=9_000.0,
        high_shelf_hz=2_900.0,
        high_shelf_db=1.2,
        pulse_rise_ms=0.16,
        pulse_decay_ms=0.52,
        noise_decay_ms=1.8,
        noise_mix=0.60,
        body_modes=(
            (420.0, 2.9, 0.72),
            (760.0, 3.8, 0.96),
            (1_320.0, 4.6, 1.05),
            (2_180.0, 5.4, 1.08),
            (3_320.0, 6.4, 1.02),
            (4_550.0, 7.6, 0.88),
            (5_900.0, 8.2, 0.56),
        ),
        has_actuation=True,
        actuation_delay_ms=1.4,
        actuation_gain=0.80,
        actuation_pulse_ms=0.20,
        actuation_bounce_ms=3.4,
        actuation_modes=(
            (3_150.0, 8.5, 1.08),
            (4_420.0, 9.5, 1.05),
            (5_750.0, 9.8, 0.65),
        ),
        chassis_hz=370.0,
        chassis_q=1.8,
        chassis_gain=0.55,
        rebound_delay_ms=26.0,
        rebound_gain=0.065,
        drive=1.35,
    ),
    "brown": ProfileSpec(
        duration_ms=138.0,
        hpf_hz=175.0,
        lpf_hz=7_200.0,
        high_shelf_hz=2_800.0,
        high_shelf_db=-2.0,
        pulse_rise_ms=0.28,
        pulse_decay_ms=0.82,
        noise_decay_ms=2.7,
        noise_mix=0.62,
        body_modes=(
            (330.0, 2.8, 0.68),
            (565.0, 3.4, 1.02),
            (940.0, 4.2, 1.18),
            (1_520.0, 4.8, 1.02),
            (2_310.0, 5.4, 0.72),
            (3_320.0, 5.8, 0.44),
        ),
        has_actuation=True,
        actuation_delay_ms=1.8,
        actuation_gain=0.64,
        actuation_pulse_ms=0.40,
        actuation_bounce_ms=0.0,
        actuation_modes=(
            (1_520.0, 5.5, 0.96),
            (2_360.0, 6.2, 0.98),
            (3_180.0, 6.5, 0.68),
        ),
        chassis_hz=315.0,
        chassis_q=1.9,
        chassis_gain=0.54,
        rebound_delay_ms=25.0,
        rebound_gain=0.055,
        drive=1.25,
    ),
    "red": ProfileSpec(
        duration_ms=132.0,
        hpf_hz=175.0,
        lpf_hz=8_200.0,
        high_shelf_hz=3_400.0,
        high_shelf_db=-0.8,
        pulse_rise_ms=0.22,
        pulse_decay_ms=0.66,
        noise_decay_ms=2.2,
        noise_mix=0.50,
        body_modes=(
            (385.0, 3.0, 0.66),
            (660.0, 3.8, 1.05),
            (1_080.0, 4.6, 1.24),
            (1_720.0, 5.0, 1.10),
            (2_650.0, 5.4, 0.82),
            (3_750.0, 5.8, 0.52),
        ),
        has_actuation=False,
        actuation_delay_ms=0.0,
        actuation_gain=0.0,
        actuation_pulse_ms=0.0,
        actuation_bounce_ms=0.0,
        actuation_modes=(),
        chassis_hz=345.0,
        chassis_q=1.8,
        chassis_gain=0.50,
        rebound_delay_ms=23.0,
        rebound_gain=0.050,
        drive=1.20,
    ),
    "thock": ProfileSpec(
        duration_ms=152.0,
        hpf_hz=165.0,
        lpf_hz=4_600.0,
        high_shelf_hz=2_250.0,
        high_shelf_db=-7.5,
        pulse_rise_ms=0.38,
        pulse_decay_ms=1.15,
        noise_decay_ms=3.6,
        noise_mix=0.44,
        body_modes=(
            (275.0, 3.1, 1.02),
            (455.0, 3.5, 1.24),
            (745.0, 4.1, 1.18),
            (1_180.0, 4.6, 0.78),
            (1_820.0, 5.0, 0.44),
        ),
        has_actuation=False,
        actuation_delay_ms=0.0,
        actuation_gain=0.0,
        actuation_pulse_ms=0.0,
        actuation_bounce_ms=0.0,
        actuation_modes=(),
        chassis_hz=265.0,
        chassis_q=2.0,
        chassis_gain=0.82,
        rebound_delay_ms=29.0,
        rebound_gain=0.045,
        drive=1.30,
    ),
}

# (freq_scale, pulse_scale, duration_scale, extra_shelf_db, stab_taps)
CATEGORY_MODS = {
    "standard": (1.00, 1.00, 1.00, 0.0, 0),
    "spacebar": (0.67, 1.35, 1.28, -2.0, 2),
    "enterBackspace": (0.81, 1.15, 1.14, -1.0, 1),
    "modifier": (0.88, 1.06, 0.96, -1.5, 0),
}


# ---------------------------------------------------------------------------
# Audio EQ Cookbook exact 2nd-order filter frequency responses on rfft grid
# ---------------------------------------------------------------------------

def _eval_biquad(
    freqs: np.ndarray,
    b0: float,
    b1: float,
    b2: float,
    a0: float,
    a1: float,
    a2: float,
) -> np.ndarray:
    w = 2.0 * np.pi * freqs / SAMPLE_RATE
    z1 = np.exp(-1j * w)
    z2 = z1 * z1
    num = b0 + b1 * z1 + b2 * z2
    den = a0 + a1 * z1 + a2 * z2
    return num / np.where(np.abs(den) < 1e-12, 1e-12, den)


def biquad_bp(freqs: np.ndarray, f0: float, q: float) -> np.ndarray:
    f0 = float(np.clip(f0, 30.0, SAMPLE_RATE * 0.46))
    w0 = 2.0 * math.pi * f0 / SAMPLE_RATE
    alpha = math.sin(w0) / (2.0 * max(q, 0.1))
    cos_w0 = math.cos(w0)
    # Constant 0 dB peak gain bandpass
    return _eval_biquad(freqs, alpha, 0.0, -alpha, 1.0 + alpha, -2.0 * cos_w0, 1.0 - alpha)


def biquad_hp(freqs: np.ndarray, f0: float, q: float = 0.70710678) -> np.ndarray:
    f0 = float(np.clip(f0, 20.0, SAMPLE_RATE * 0.46))
    w0 = 2.0 * math.pi * f0 / SAMPLE_RATE
    alpha = math.sin(w0) / (2.0 * max(q, 0.1))
    cos_w0 = math.cos(w0)
    b0 = (1.0 + cos_w0) * 0.5
    b1 = -(1.0 + cos_w0)
    b2 = b0
    return _eval_biquad(freqs, b0, b1, b2, 1.0 + alpha, -2.0 * cos_w0, 1.0 - alpha)


def biquad_lp(freqs: np.ndarray, f0: float, q: float = 0.70710678) -> np.ndarray:
    f0 = float(np.clip(f0, 80.0, SAMPLE_RATE * 0.48))
    w0 = 2.0 * math.pi * f0 / SAMPLE_RATE
    alpha = math.sin(w0) / (2.0 * max(q, 0.1))
    cos_w0 = math.cos(w0)
    b0 = (1.0 - cos_w0) * 0.5
    b1 = 1.0 - cos_w0
    b2 = b0
    return _eval_biquad(freqs, b0, b1, b2, 1.0 + alpha, -2.0 * cos_w0, 1.0 - alpha)


def biquad_highshelf(freqs: np.ndarray, f0: float, gain_db: float, slope: float = 0.8) -> np.ndarray:
    if abs(gain_db) < 1e-4:
        return np.ones_like(freqs, dtype=np.complex128)
    f0 = float(np.clip(f0, 100.0, SAMPLE_RATE * 0.46))
    a = 10.0 ** (gain_db / 40.0)
    w0 = 2.0 * math.pi * f0 / SAMPLE_RATE
    cos_w0 = math.cos(w0)
    sin_w0 = math.sin(w0)
    alpha = sin_w0 * 0.5 * math.sqrt((a + 1.0 / a) * (1.0 / slope - 1.0) + 2.0)
    two_sqrt_a_alpha = 2.0 * math.sqrt(a) * alpha

    b0 = a * ((a + 1.0) + (a - 1.0) * cos_w0 + two_sqrt_a_alpha)
    b1 = -2.0 * a * ((a - 1.0) + (a + 1.0) * cos_w0)
    b2 = a * ((a + 1.0) + (a - 1.0) * cos_w0 - two_sqrt_a_alpha)
    a0 = (a + 1.0) - (a - 1.0) * cos_w0 + two_sqrt_a_alpha
    a1 = 2.0 * ((a - 1.0) - (a + 1.0) * cos_w0)
    a2 = (a + 1.0) - (a - 1.0) * cos_w0 - two_sqrt_a_alpha
    return _eval_biquad(freqs, b0, b1, b2, a0, a1, a2)


def apply_fft_response(signal: np.ndarray, response: np.ndarray) -> np.ndarray:
    n = len(signal)
    spec = np.fft.rfft(signal, n=n)
    return np.fft.irfft(spec * response, n=n)


# ---------------------------------------------------------------------------
# Physical micro-impact excitation primitives
# ---------------------------------------------------------------------------

def hertzian_pulse(n: int, start_ms: float, rise_ms: float, decay_ms: float) -> np.ndarray:
    """Asymmetric physical contact impulse (fast rise, smooth exponential release)."""
    t_ms = np.arange(n, dtype=np.float64) * (1000.0 / SAMPLE_RATE)
    out = np.zeros(n, dtype=np.float64)
    start = start_ms
    rise = max(0.08, rise_ms)
    decay = max(0.15, decay_ms)

    mask_rise = (t_ms >= start) & (t_ms < start + rise)
    if np.any(mask_rise):
        u = (t_ms[mask_rise] - start) / rise
        out[mask_rise] = 0.5 * (1.0 - np.cos(np.pi * u))

    mask_decay = t_ms >= start + rise
    if np.any(mask_decay):
        dt = t_ms[mask_decay] - (start + rise)
        out[mask_decay] = np.exp(-dt / decay)

    return out


def noise_burst(
    n: int,
    start_ms: float,
    decay_ms: float,
    rng: np.random.Generator,
    attack_ms: float = 0.15,
) -> np.ndarray:
    """Short colored transient noise burst simulating polymer/metal contact roughness."""
    t_ms = np.arange(n, dtype=np.float64) * (1000.0 / SAMPLE_RATE)
    env = np.zeros(n, dtype=np.float64)
    mask_rise = (t_ms >= start_ms) & (t_ms < start_ms + attack_ms)
    if np.any(mask_rise):
        env[mask_rise] = (t_ms[mask_rise] - start_ms) / max(attack_ms, 0.05)
    mask_decay = t_ms >= start_ms + attack_ms
    if np.any(mask_decay):
        dt = t_ms[mask_decay] - (start_ms + attack_ms)
        env[mask_decay] = np.exp(-dt / max(decay_ms, 0.2))

    raw = rng.standard_normal(n)
    # Mild differentiation accentuates crisp physical edge over flat hiss
    textured = np.empty_like(raw)
    textured[0] = raw[0]
    textured[1:] = 0.65 * raw[1:] + 0.35 * (raw[1:] - raw[:-1])
    return textured * env


def add_early_reflections(signal: np.ndarray, reflections: Tuple[Tuple[float, float], ...]) -> np.ndarray:
    out = signal.copy()
    n = len(signal)
    for delay_ms, gain in reflections:
        shift = int(round(delay_ms * SAMPLE_RATE / 1000.0))
        if 0 < shift < n:
            out[shift:] += signal[:-shift] * gain
    return out


def synthesize_take(profile_id: str, category: str, seed: int) -> np.ndarray:
    spec = PROFILES[profile_id]
    freq_scale, pulse_scale, dur_scale, extra_shelf_db, stab_taps = CATEGORY_MODS[category]
    rng = np.random.default_rng(seed)

    # Organic per-take micro-variations (eliminates machine-gun effect)
    take_freq_jitter = float(rng.uniform(0.965, 1.035))
    take_pulse_jitter = float(rng.uniform(0.92, 1.08))
    take_timing_jitter = float(rng.uniform(-0.65, 0.65))
    take_shelf_jitter = float(rng.uniform(-1.5, 1.5))

    total_ms = spec.duration_ms * dur_scale
    n = max(4_800, int(round(total_ms * SAMPLE_RATE / 1000.0)))
    freqs = np.fft.rfftfreq(n, d=1.0 / SAMPLE_RATE)

    f_mult = freq_scale * take_freq_jitter
    p_mult = pulse_scale * take_pulse_jitter

    # 1. Bottom-out impact excitation (primary keycap-to-housing hit)
    bottom_t_ms = max(3.6, 5.2 + take_timing_jitter)
    bottom_pulse = hertzian_pulse(
        n,
        start_ms=bottom_t_ms,
        rise_ms=spec.pulse_rise_ms * p_mult,
        decay_ms=spec.pulse_decay_ms * p_mult,
    )
    bottom_noise = noise_burst(
        n,
        start_ms=bottom_t_ms,
        decay_ms=spec.noise_decay_ms * p_mult,
        rng=rng,
        attack_ms=0.14 * p_mult,
    )
    bottom_exc = bottom_pulse + spec.noise_mix * bottom_noise

    # Modal resonator bank for keycap cavity, housing, and plate
    body_h = np.zeros_like(freqs, dtype=np.complex128)
    for base_f, q, gain in spec.body_modes:
        mode_f = base_f * f_mult * float(rng.uniform(0.985, 1.015))
        mode_q = q * float(rng.uniform(0.92, 1.08))
        body_h += gain * biquad_bp(freqs, mode_f, mode_q)

    # Broad chassis resonance (kept well above 150 Hz)
    chassis_f = max(195.0, spec.chassis_hz * f_mult)
    body_h += spec.chassis_gain * biquad_bp(freqs, chassis_f, spec.chassis_q)
    signal = apply_fft_response(bottom_exc, body_h)

    # 2. Optional actuation micro-event (click bar or tactile leaf bump)
    if spec.has_actuation:
        act_t_ms = max(1.0, spec.actuation_delay_ms + take_timing_jitter * 0.4)
        act_exc = hertzian_pulse(
            n,
            start_ms=act_t_ms,
            rise_ms=0.12,
            decay_ms=spec.actuation_pulse_ms * take_pulse_jitter,
        ) + 0.72 * noise_burst(
            n,
            start_ms=act_t_ms,
            decay_ms=1.15 * take_pulse_jitter,
            rng=rng,
            attack_ms=0.08,
        )
        if spec.actuation_bounce_ms > 0.0:
            bounce_t = act_t_ms + spec.actuation_bounce_ms + float(rng.uniform(-0.35, 0.35))
            act_exc += 0.34 * (
                hertzian_pulse(n, bounce_t, 0.12, 0.18)
                + 0.65 * noise_burst(n, bounce_t, 0.9, rng, attack_ms=0.08)
            )

        act_h = np.zeros_like(freqs, dtype=np.complex128)
        for base_f, q, gain in spec.actuation_modes:
            act_h += gain * biquad_bp(freqs, base_f * f_mult * float(rng.uniform(0.97, 1.03)), q)
        signal += spec.actuation_gain * apply_fft_response(act_exc, act_h)

    # 3. Subtle stem-slide pre-friction (linear/thock realism)
    if not spec.has_actuation:
        slide_t = max(0.8, bottom_t_ms - float(rng.uniform(1.8, 2.8)))
        slide_exc = noise_burst(n, slide_t, 1.8, rng, attack_ms=0.35)
        slide_h = biquad_bp(freqs, (1_900.0 if profile_id == "red" else 1_150.0) * f_mult, 2.4)
        signal += (0.09 if profile_id == "red" else 0.07) * apply_fft_response(slide_exc, slide_h)

    # 4. Subtle stabilizer wire ticks for spacebar / enter / backspace
    if stab_taps > 0:
        stab_h = (
            0.85 * biquad_bp(freqs, 3_250.0 * float(rng.uniform(0.95, 1.05)), 6.5)
            + 0.65 * biquad_bp(freqs, 4_550.0 * float(rng.uniform(0.95, 1.05)), 7.2)
        )
        for tap_idx in range(stab_taps):
            tap_t = bottom_t_ms + 0.9 + tap_idx * 2.2 + float(rng.uniform(-0.3, 0.4))
            tap_exc = hertzian_pulse(n, tap_t, 0.10, 0.22) + 0.8 * noise_burst(n, tap_t, 1.1, rng, 0.08)
            tap_gain = 0.11 if tap_idx == 0 else 0.06
            signal += tap_gain * apply_fft_response(tap_exc, stab_h)

    # 5. Subtle low-level rebound settling
    reb_t = spec.rebound_delay_ms * dur_scale + float(rng.uniform(-2.0, 2.5))
    reb_exc = (
        hertzian_pulse(n, reb_t, 0.22, 0.45)
        + 0.65 * noise_burst(n, reb_t, 1.7, rng, attack_ms=0.14)
    )
    reb_h = biquad_bp(freqs, 1_180.0 * f_mult, 3.0) + 0.6 * biquad_bp(freqs, 620.0 * f_mult, 2.5)
    signal += spec.rebound_gain * apply_fft_response(reb_exc, reb_h)

    # 6. Desk/case early reflections for natural physical space
    signal = add_early_reflections(signal, ((1.1, 0.13), (2.3, 0.07), (4.2, 0.035)))

    # 7. Spectral shaping: cascaded high-pass (no 808 kick), low-pass smoothing, material shelf
    # Keep spacebar HPF strictly high enough so sub-150 Hz energy stays well under 6%.
    hpf_cutoff = max(168.0, spec.hpf_hz * (0.95 if category == "spacebar" else 1.0))
    hp_stage = biquad_hp(freqs, hpf_cutoff, 0.70710678)
    lp_stage = biquad_lp(freqs, spec.lpf_hz * (0.92 if category == "spacebar" else 1.0), 0.70710678)
    shelf_stage = biquad_highshelf(
        freqs,
        spec.high_shelf_hz,
        spec.high_shelf_db + extra_shelf_db + take_shelf_jitter,
    )
    signal = apply_fft_response(signal, hp_stage * hp_stage * lp_stage * shelf_stage)

    # 8. Gentle polymer saturation + final 150 Hz cleanup + fade-out + normalization
    rms_pre = float(np.sqrt(np.mean(signal * signal))) + 1e-12
    signal = np.tanh((signal / (rms_pre * 4.2)) * spec.drive)

    # Re-apply a single gentle HPF after tanh so saturation harmonics never leak below 150 Hz
    signal = apply_fft_response(signal, hp_stage)

    # Clean cosine fade-in (0.4 ms) and fade-out (10 ms) to exact zero
    fade_in = int(round(0.4 * SAMPLE_RATE / 1000.0))
    fade_out = int(round(10.0 * SAMPLE_RATE / 1000.0))
    if fade_in > 1:
        signal[:fade_in] *= 0.5 * (1.0 - np.cos(np.linspace(0.0, np.pi, fade_in)))
    if fade_out > 1:
        signal[-fade_out:] *= 0.5 * (1.0 + np.cos(np.linspace(0.0, np.pi, fade_out)))

    # Remove DC offset and enforce exact zero tail
    signal -= np.mean(signal)
    tail_zero = int(round(2.5 * SAMPLE_RATE / 1000.0))
    signal[-tail_zero:] *= np.linspace(1.0, 0.0, tail_zero)
    signal[-1] = 0.0

    peak = float(np.max(np.abs(signal)))
    if peak < 1e-9:
        raise RuntimeError(f"Synthesized silent signal for {profile_id}/{category} (seed={seed})")
    signal *= TARGET_PEAK / peak

    return signal


# ---------------------------------------------------------------------------
# File I/O
# ---------------------------------------------------------------------------

def write_wav(path: str, samples: np.ndarray) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    pcm = np.clip(np.round(samples * 32767.0), -32768, 32767).astype("<i2")
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(pcm.tobytes())


def read_wav(path: str) -> Tuple[np.ndarray, int, int, int]:
    with wave.open(path, "rb") as wf:
        channels = wf.getnchannels()
        sampwidth = wf.getsampwidth()
        framerate = wf.getframerate()
        raw = wf.readframes(wf.getnframes())
    samples = np.frombuffer(raw, dtype="<i2").astype(np.float64) / 32768.0
    return samples, framerate, channels, sampwidth


def expected_take_names() -> List[str]:
    names = [f"standard_{i:02d}.wav" for i in range(1, STANDARD_VARIANTS + 1)]
    names.extend(("spacebar.wav", "enterBackspace.wav", "modifier.wav"))
    return names


def generate_assets() -> None:
    print("Generating clean-room physical-modeling mechanical switch sounds...")
    for p_idx, profile_id in enumerate(PROFILE_ORDER):
        for c_idx, category in enumerate(("standard", "spacebar", "enterBackspace", "modifier")):
            count = STANDARD_VARIANTS if category == "standard" else 1
            for take_idx in range(count):
                seed = 20261226 + p_idx * 10_000 + c_idx * 1_000 + take_idx * 73
                samples = synthesize_take(profile_id, category, seed)
                stem = f"standard_{take_idx + 1:02d}" if category == "standard" else category
                wav_path = os.path.join(NATIVE_SOUNDS_DIR, profile_id, f"{stem}.wav")
                write_wav(wav_path, samples)
        print(f"  [{profile_id}] generated 9 WAV takes")


# ---------------------------------------------------------------------------
# Objective Acoustic QA Gate
# ---------------------------------------------------------------------------

def measure_wav(samples: np.ndarray, sr: int) -> Tuple[float, float, float, float]:
    """Returns (duration_ms, peak_dbfs, centroid_hz, sub150_energy_ratio)."""
    duration_ms = len(samples) * 1000.0 / sr
    peak = float(np.max(np.abs(samples)))
    peak_dbfs = 20.0 * math.log10(max(peak, 1e-12))

    # Zero-padded FFT for clean low-frequency resolution
    n_fft = max(8_192, 1 << (len(samples) - 1).bit_length())
    mag = np.abs(np.fft.rfft(samples, n=n_fft))
    power = mag * mag
    freqs = np.fft.rfftfreq(n_fft, d=1.0 / sr)
    total_power = float(np.sum(power)) + 1e-18

    centroid_hz = float(np.sum(freqs * mag) / (np.sum(mag) + 1e-18))
    sub150_ratio = float(np.sum(power[freqs < 150.0]) / total_power)
    return duration_ms, peak_dbfs, centroid_hz, sub150_ratio


def sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        h.update(f.read())
    return h.hexdigest()


def verify_assets() -> bool:
    failures: List[str] = []
    profile_std_centroids: dict[str, float] = {}
    profile_space_centroids: dict[str, float] = {}

    print("\nAcoustic QA Summary (per profile):")
    print(f"{'profile':<8} {'std_dur(ms)':>11} {'peak(dBFS)':>11} {'std_ctr(Hz)':>12} {'spc_ctr(Hz)':>12} {'max_sub150':>11} {'uniq_std':>9}")
    print("-" * 80)

    for profile_id in PROFILE_ORDER:
        std_centroids: List[float] = []
        std_hashes = set()
        durs: List[float] = []
        peaks: List[float] = []
        max_sub150 = 0.0
        space_ctr = 0.0

        for wav_name in expected_take_names():
            stem = os.path.splitext(wav_name)[0]
            wav_path = os.path.join(NATIVE_SOUNDS_DIR, profile_id, wav_name)

            if not os.path.isfile(wav_path) or os.path.getsize(wav_path) == 0:
                failures.append(f"missing/empty WAV: {wav_path}")
                continue

            samples, sr, ch, sw = read_wav(wav_path)
            if sr != SAMPLE_RATE or ch != 1 or sw != 2:
                failures.append(f"bad WAV format {profile_id}/{wav_name}: sr={sr}, ch={ch}, sw={sw}")
            if len(samples) < 4_500:
                failures.append(f"too short {profile_id}/{wav_name}: {len(samples)} frames")

            peak = float(np.max(np.abs(samples)))
            if not (0.70 <= peak <= 0.95):
                failures.append(f"peak out of range {profile_id}/{wav_name}: {peak:.4f}")

            mean_dc = abs(float(np.mean(samples)))
            if mean_dc >= 0.002:
                failures.append(f"DC offset too high {profile_id}/{wav_name}: {mean_dc:.5f}")

            tail_samples = int(round(0.002 * sr))
            tail_max = float(np.max(np.abs(samples[-tail_samples:])))
            if tail_max >= 0.002:
                failures.append(f"tail not quiet {profile_id}/{wav_name}: {tail_max:.5f}")

            dur_ms, peak_dbfs, centroid_hz, sub150 = measure_wav(samples, sr)
            if sub150 >= 0.06:
                failures.append(f"sub-150Hz too high {profile_id}/{wav_name}: {sub150 * 100:.2f}%")

            max_sub150 = max(max_sub150, sub150)
            peaks.append(peak_dbfs)
            if stem.startswith("standard_"):
                durs.append(dur_ms)
                std_centroids.append(centroid_hz)
                std_hashes.add(sha256_file(wav_path))
            elif stem == "spacebar":
                space_ctr = centroid_hz

        if len(std_hashes) != STANDARD_VARIANTS:
            failures.append(f"{profile_id}: expected {STANDARD_VARIANTS} unique standard takes, got {len(std_hashes)}")

        avg_std_ctr = float(np.mean(std_centroids)) if std_centroids else 0.0
        avg_dur = float(np.mean(durs)) if durs else 0.0
        avg_peak = float(np.mean(peaks)) if peaks else 0.0
        profile_std_centroids[profile_id] = avg_std_ctr
        profile_space_centroids[profile_id] = space_ctr

        if space_ctr >= avg_std_ctr:
            failures.append(
                f"{profile_id}: spacebar centroid ({space_ctr:.0f} Hz) must be lower than standard ({avg_std_ctr:.0f} Hz)"
            )

        print(
            f"{profile_id:<8} {avg_dur:>10.1f} {avg_peak:>11.2f} {avg_std_ctr:>12.0f} "
            f"{space_ctr:>12.0f} {max_sub150 * 100:>10.2f}% {len(std_hashes):>9}"
        )

    # Distinct profile spectral separation
    if not (profile_std_centroids["thock"] < profile_std_centroids["brown"] < profile_std_centroids["blue"]):
        failures.append(
            f"centroid order failed: thock={profile_std_centroids['thock']:.0f} "
            f"brown={profile_std_centroids['brown']:.0f} blue={profile_std_centroids['blue']:.0f}"
        )
    if not (profile_std_centroids["thock"] < profile_std_centroids["red"] < profile_std_centroids["blue"]):
        failures.append(
            f"centroid order failed: thock={profile_std_centroids['thock']:.0f} "
            f"red={profile_std_centroids['red']:.0f} blue={profile_std_centroids['blue']:.0f}"
        )

    if failures:
        print("\nAcoustic QA FAILED:", file=sys.stderr)
        for item in failures:
            print(f"  - {item}", file=sys.stderr)
        return False

    print("\nAcoustic QA: PASSED (36 WAV, zero third-party audio dependencies)")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description="Clean-room DDalGGak switch sound synthesizer")
    parser.add_argument("--verify-only", action="store_true", help="Verify existing audio assets without regenerating")
    args = parser.parse_args()

    if not args.verify_only:
        generate_assets()
    return 0 if verify_assets() else 1


if __name__ == "__main__":
    raise SystemExit(main())
