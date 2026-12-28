"""
Procedural Audio & Music Synthesizer for THE LAST MEMORY.
Generates seamless regional ambient music loops, emotional narrative motifs,
environmental loops (campfire, rain, waterfall), and crisp gameplay SFX.
"""
import os
import wave
import numpy as np

SR = 22050
OUT_MUS = "/home/antigravity/the_last_memory/assets/audio/music"
OUT_SFX = "/home/antigravity/the_last_memory/assets/audio/sfx"
os.makedirs(OUT_MUS, exist_ok=True)
os.makedirs(OUT_SFX, exist_ok=True)

def save_wav(path, samples, volume=0.65):
    samples = np.nan_to_num(samples)
    peak = np.max(np.abs(samples))
    if peak > 1e-6:
        samples = samples / max(peak, 1.0) * volume
    pcm = np.clip(samples * 32767.0, -32768, 32767).astype(np.int16)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())

def add_reverb(sig, delays_ms=(73, 131, 211), decay=0.32):
    out = sig.copy()
    for i, d_ms in enumerate(delays_ms):
        shift = int(SR * d_ms / 1000.0)
        if shift < len(sig):
            g = decay * (0.7 ** i)
            out[shift:] += sig[:-shift] * g
    return out

def synth_pad(freq, dur, detune=0.004):
    t = np.linspace(0, dur, int(SR * dur), endpoint=False)
    env = np.minimum(1.0, t / 0.35) * np.minimum(1.0, (dur - t) / 0.45)
    s = (
        0.5 * np.sin(2 * np.pi * freq * t)
        + 0.3 * np.sin(2 * np.pi * freq * (1 + detune) * t)
        + 0.2 * np.sin(2 * np.pi * freq * 0.5 * t)
    )
    return s * env * 0.28

def synth_harp_note(freq, dur, bright=0.35):
    t = np.linspace(0, dur, int(SR * dur), endpoint=False)
    env = np.minimum(1.0, t / 0.015) * np.exp(-t * 2.6)
    s = (
        np.sin(2 * np.pi * freq * t)
        + bright * np.sin(2 * np.pi * freq * 2.0 * t) * np.exp(-t * 4.0)
        + 0.12 * np.sin(2 * np.pi * freq * 3.0 * t) * np.exp(-t * 6.0)
    )
    return s * env * 0.32

def midi_to_hz(m):
    return 440.0 * (2.0 ** ((m - 69) / 12.0))

def generate_ambient_track(name, chords, melody_notes, tempo_sec=16.0, pad_bright=0.3, pulse=False):
    total_samples = int(SR * tempo_sec)
    buf = np.zeros(total_samples, dtype=np.float64)
    chord_dur = tempo_sec / len(chords)

    for idx, ch in enumerate(chords):
        start = int(idx * chord_dur * SR)
        for m in ch:
            pad = synth_pad(midi_to_hz(m), chord_dur + 0.4)
            end = min(total_samples, start + len(pad))
            buf[start:end] += pad[:end - start]

    step_dur = tempo_sec / len(melody_notes)
    for idx, m in enumerate(melody_notes):
        if m is None:
            continue
        start = int(idx * step_dur * SR)
        note = synth_harp_note(midi_to_hz(m), min(2.4, step_dur * 2.2), bright=pad_bright)
        end = min(total_samples, start + len(note))
        buf[start:end] += note[:end - start]

    if pulse:
        # Subtle boss bass pulse
        steps = int(tempo_sec * 4)
        for i in range(steps):
            start = int((i / 4.0) * SR)
            t = np.linspace(0, 0.22, int(SR * 0.22), endpoint=False)
            bass = np.sin(2 * np.pi * midi_to_hz(chords[(i * len(chords)) // steps][0] - 12) * t) * np.exp(-t * 14) * 0.4
            end = min(total_samples, start + len(bass))
            buf[start:end] += bass[:end - start]

    buf = add_reverb(buf, decay=0.36)
    # Crossfade loop boundaries smoothly
    xf = int(SR * 0.4)
    buf[:xf] = buf[:xf] * np.linspace(0.4, 1.0, xf) + buf[-xf:] * np.linspace(0.6, 0.0, xf)
    save_wav(os.path.join(OUT_MUS, f"{name}.wav"), buf, volume=0.48)

def generate_all_music():
    # Title theme: D minor / F major nostalgic arpeggio
    generate_ambient_track(
        "title_theme",
        [[50, 57, 62], [48, 55, 60], [46, 53, 58], [45, 52, 57]],
        [62, 69, 65, 64, 62, None, 60, 67, 64, None, 58, 65, 62, 60, 57, None],
        tempo_sec=16.0, pad_bright=0.4
    )
    # Whispering Forest: peaceful G Dorian / D pentatonic
    generate_ambient_track(
        "forest_ambient",
        [[50, 57, 62], [55, 62, 67], [53, 60, 65], [50, 57, 62]],
        [69, None, 74, 72, None, 69, 67, None, 65, 69, None, 72, 67, None, 69, None],
        tempo_sec=16.0, pad_bright=0.25
    )
    # Valley of Waters: crystalline Lydian shimmer
    generate_ambient_track(
        "water_ambient",
        [[48, 55, 64], [50, 57, 66], [52, 59, 67], [50, 57, 64]],
        [72, 76, 79, None, 74, 78, 81, None, 76, 79, 83, None, 79, 76, 74, None],
        tempo_sec=16.0, pad_bright=0.45
    )
    # Village of the Forgotten: fragile music-box A minor
    generate_ambient_track(
        "village_ambient",
        [[45, 52, 60], [41, 48, 57], [43, 50, 59], [40, 47, 56]],
        [69, 72, 71, None, 67, 69, 64, None, 67, 71, 69, None, 64, None, 62, None],
        tempo_sec=16.0, pad_bright=0.35
    )
    # Ashen Forest: low ominous wind drone & sparse chimes
    generate_ambient_track(
        "ashen_ambient",
        [[40, 47, 55], [38, 45, 53], [39, 46, 54], [36, 43, 52]],
        [67, None, None, 64, None, None, 66, None, 63, None, None, 62, None, None, 59, None],
        tempo_sec=16.0, pad_bright=0.18
    )
    # Mountains of Silence: wide fifths & glacial chords
    generate_ambient_track(
        "mountain_ambient",
        [[43, 50, 62], [45, 52, 64], [48, 55, 67], [43, 50, 59]],
        [74, None, 79, None, 76, None, 81, None, 79, None, 74, None, 71, None, None, None],
        tempo_sec=16.0, pad_bright=0.5
    )
    # Sanctuary of the Last Memory: emotional resolution
    generate_ambient_track(
        "sanctuary_ambient",
        [[50, 57, 65], [48, 55, 64], [46, 53, 62], [50, 57, 69]],
        [69, 74, 77, 76, 74, None, 72, 76, 74, 72, 69, None, 70, 74, 72, 69],
        tempo_sec=16.0, pad_bright=0.45
    )
    # Boss Theme: urgent dramatic pulse
    generate_ambient_track(
        "boss_theme",
        [[45, 52, 57], [46, 53, 58], [43, 50, 55], [44, 51, 56]],
        [69, 72, 76, 72, 70, 74, 77, 74, 67, 70, 74, 70, 68, 71, 75, 71],
        tempo_sec=12.0, pad_bright=0.55, pulse=True
    )

def generate_sfx():
    rng = np.random.default_rng(42)
    # 1. Footsteps (grass & stone)
    for name, f0, dur in [("footstep_grass", 240, 0.08), ("footstep_stone", 480, 0.07)]:
        t = np.linspace(0, dur, int(SR * dur), endpoint=False)
        noise = rng.normal(0, 1, len(t)) * np.exp(-t * 45)
        thump = np.sin(2 * np.pi * f0 * np.exp(-t * 18) * t) * np.exp(-t * 50)
        save_wav(os.path.join(OUT_SFX, f"{name}.wav"), noise * 0.35 + thump * 0.65, 0.45)

    # 2. Sword / Echo Blade Slash
    t = np.linspace(0, 0.22, int(SR * 0.22), endpoint=False)
    sweep = np.sin(2 * np.pi * (820 * np.exp(-t * 8) + 180) * t) * np.exp(-t * 14)
    whoosh = rng.normal(0, 0.6, len(t)) * np.sin(np.pi * t / 0.22) ** 2
    save_wav(os.path.join(OUT_SFX, "slash.wav"), sweep * 0.55 + whoosh * 0.45, 0.65)

    # 3. Dodge Roll
    t = np.linspace(0, 0.24, int(SR * 0.24), endpoint=False)
    w = rng.normal(0, 1, len(t)) * np.sin(np.pi * t / 0.24) * 0.5
    s = np.sin(2 * np.pi * (320 - 180 * t / 0.24) * t) * np.exp(-t * 10) * 0.4
    save_wav(os.path.join(OUT_SFX, "dodge.wav"), w + s, 0.55)

    # 4. Hit Enemy / Hit Player
    t = np.linspace(0, 0.18, int(SR * 0.18), endpoint=False)
    hit_e = np.sin(2 * np.pi * 190 * np.exp(-t * 15) * t) * np.exp(-t * 22) + rng.normal(0, 0.4, len(t)) * np.exp(-t * 30)
    save_wav(os.path.join(OUT_SFX, "hit_enemy.wav"), hit_e, 0.7)
    hit_p = np.sin(2 * np.pi * 120 * np.exp(-t * 12) * t) * np.exp(-t * 18) + rng.normal(0, 0.5, len(t)) * np.exp(-t * 25)
    save_wav(os.path.join(OUT_SFX, "hit_player.wav"), hit_p, 0.75)

    # 5. Pickup & Heal & UI Click
    t = np.linspace(0, 0.28, int(SR * 0.28), endpoint=False)
    pk = np.sin(2 * np.pi * 660 * t) * (t < 0.12) * np.exp(-t * 10) + np.sin(2 * np.pi * 990 * t) * (t >= 0.08) * np.exp(-(t - 0.08) * 10)
    save_wav(os.path.join(OUT_SFX, "pickup.wav"), pk, 0.55)

    t = np.linspace(0, 0.45, int(SR * 0.45), endpoint=False)
    hl = synth_harp_note(523.25, 0.45) + np.roll(synth_harp_note(659.25, 0.45), int(SR * 0.08)) + np.roll(synth_harp_note(783.99, 0.45), int(SR * 0.16))
    save_wav(os.path.join(OUT_SFX, "heal.wav"), hl[:len(t)], 0.55)

    t = np.linspace(0, 0.06, int(SR * 0.06), endpoint=False)
    save_wav(os.path.join(OUT_SFX, "ui_click.wav"), np.sin(2 * np.pi * 780 * t) * np.exp(-t * 60), 0.4)

    # 6. Chest Open, Quest Complete, Memory Unlock, Boss Roar
    t = np.linspace(0, 0.75, int(SR * 0.75), endpoint=False)
    ch = synth_harp_note(440, 0.75) + np.roll(synth_harp_note(554.37, 0.75), int(SR * 0.12)) + np.roll(synth_harp_note(659.25, 0.75), int(SR * 0.24))
    save_wav(os.path.join(OUT_SFX, "chest_open.wav"), add_reverb(ch[:len(t)]), 0.6)

    t = np.linspace(0, 1.2, int(SR * 1.2), endpoint=False)
    qc = (
        synth_harp_note(523.25, 1.2)
        + np.roll(synth_harp_note(659.25, 1.2), int(SR * 0.14))
        + np.roll(synth_harp_note(783.99, 1.2), int(SR * 0.28))
        + np.roll(synth_harp_note(1046.5, 1.2), int(SR * 0.42))
    )
    save_wav(os.path.join(OUT_SFX, "quest_complete.wav"), add_reverb(qc[:len(t)]), 0.62)

    t = np.linspace(0, 1.8, int(SR * 1.8), endpoint=False)
    mu = synth_pad(293.66, 1.8) + synth_pad(440.0, 1.8) + synth_harp_note(587.33, 1.8) + np.roll(synth_harp_note(880.0, 1.8), int(SR * 0.25))
    save_wav(os.path.join(OUT_SFX, "memory_unlock.wav"), add_reverb(mu[:len(t)], decay=0.45), 0.62)

    t = np.linspace(0, 0.9, int(SR * 0.9), endpoint=False)
    roar = (np.sin(2 * np.pi * (95 - 35 * t) * t) + 0.5 * np.sin(2 * np.pi * 142 * t)) * np.exp(-t * 2.5) + rng.normal(0, 0.35, len(t)) * np.exp(-t * 3.0)
    save_wav(os.path.join(OUT_SFX, "boss_roar.wav"), roar, 0.72)

    # 7. Environmental loops (3.0s seamless loops: rain, campfire, waterfall)
    dur = 3.0
    n = int(SR * dur)
    rain = rng.normal(0, 0.3, n)
    # Soften rain with moving average low-pass
    rain = np.convolve(rain, np.ones(6) / 6.0, mode="same")
    save_wav(os.path.join(OUT_SFX, "rain_loop.wav"), rain, 0.32)

    waterfall = np.convolve(rng.normal(0, 0.4, n), np.ones(14) / 14.0, mode="same")
    save_wav(os.path.join(OUT_SFX, "waterfall_loop.wav"), waterfall, 0.36)

    crackle = np.convolve(rng.normal(0, 0.12, n), np.ones(18) / 18.0, mode="same")
    for k in range(28):
        pos = rng.integers(0, n - 400)
        pop_t = np.linspace(0, 0.015, 330, endpoint=False)
        crackle[pos:pos + 330] += rng.normal(0, 0.7, 330) * np.exp(-pop_t * 220)
    save_wav(os.path.join(OUT_SFX, "campfire_crackle.wav"), crackle, 0.38)

if __name__ == "__main__":
    generate_all_music()
    generate_sfx()
    print("Generated all music tracks and SFX.")
