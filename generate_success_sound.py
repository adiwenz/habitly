import wave
import math
import struct
import os

def generate_piano_note(freq, duration, sample_rate=44100):
    n_samples = int(duration * sample_rate)
    samples = []
    
    harmonics = [
        (1.0, 1.0),
        (2.0, 0.4),
        (3.0, 0.2),
        (4.0, 0.1),
    ]
    
    for i in range(n_samples):
        t = i / sample_rate
        
        if t < 0.01:
            master_envelope = t / 0.01
        else:
            master_envelope = math.exp(-2.5 * (t - 0.01))
            
        sample_val = 0.0
        for h_mult, h_amp in harmonics:
            harmonic_decay = math.exp(-0.8 * h_mult * t) 
            sample_val += math.sin(2 * math.pi * freq * h_mult * t) * h_amp * harmonic_decay
            
        samples.append(sample_val * master_envelope)
    return samples

def mix_samples(base_samples, new_samples, offset):
    # Mix new_samples into base_samples starting at offset
    needed_len = offset + len(new_samples)
    if len(base_samples) < needed_len:
        base_samples.extend([0.0] * (needed_len - len(base_samples)))
        
    for i, val in enumerate(new_samples):
        base_samples[offset + i] += val
    return base_samples

def save_wav(filename, samples, sample_rate=44100):
    os.makedirs(os.path.dirname(filename), exist_ok=True)
    max_val = max(abs(s) for s in samples) if samples else 1.0
    if max_val == 0: max_val = 1.0
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(sample_rate)
        for s in samples:
            val = int((s / max_val) * 30000.0) 
            val = max(min(val, 32767), -32768)
            wav_file.writeframes(struct.pack('h', val))

print("Generating piano-style success.wav...")

# Arpeggio: C5, E5, G5, C6
notes = [
    (523.25, 1.5, 0.0),   # C5, duration, start_time
    (659.25, 1.5, 0.1),   # E5
    (783.99, 1.5, 0.2),   # G5
    (1046.50, 2.0, 0.3),  # C6
]

sample_rate = 44100
final_mix = []

for freq, dur, start_time in notes:
    note_samples = generate_piano_note(freq, dur, sample_rate)
    start_sample = int(start_time * sample_rate)
    final_mix = mix_samples(final_mix, note_samples, start_sample)

save_wav('assets/sounds/success.wav', final_mix)
print("Done.")
