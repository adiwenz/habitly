import wave
import math
import struct
import os

def generate_note(freq, duration, sample_rate=44100):
    n_samples = int(duration * sample_rate)
    samples = []
    for i in range(n_samples):
        t = i / sample_rate
        # Envelope
        if t < 0.05:
            envelope = t / 0.05
        else:
            envelope = math.exp(-3 * (t - 0.05))
        
        value = (
            1.0 * math.sin(2 * math.pi * freq * t) +
            0.5 * math.sin(2 * math.pi * (freq * 2) * t)
        )
        samples.append(value * envelope)
    return samples

def generate_success_sound(filename, sample_rate=44100):
    os.makedirs(os.path.dirname(filename), exist_ok=True)
    
    # C Major Arpeggio: C5, E5, G5, C6
    notes = [
        (523.25, 0.15), # C5
        (659.25, 0.15), # E5
        (783.99, 0.15), # G5
        (1046.50, 0.4), # C6
    ]
    
    all_samples = []
    
    # We want them to overlap slightly or play in sequence? Sequence is easier for raw PCM.
    # Let's just append them for now, maybe with a tiny bit of silence or just direct.
    
    for freq, dur in notes:
        all_samples.extend(generate_note(freq, dur, sample_rate))
        
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(sample_rate)
        
        for sample_val in all_samples:
             # Normalize/Scale. 
             # Each note envelope peaks around 1.0 (before 1.0+0.5=1.5 scaling).
             # Let's scale carefully.
             val = int((sample_val / 1.5) * 32000.0)
             val = max(min(val, 32767), -32768)
             wav_file.writeframes(struct.pack('h', val))

print("Generating success.wav...")
generate_success_sound('assets/sounds/success.wav')
print("Done.")
