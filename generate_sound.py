import wave
import math
import struct
import os
import random

def generate_piano_note(freq, duration, sample_rate=44100):
    n_samples = int(duration * sample_rate)
    samples = []
    
    # Piano-like harmonic weights and decay rates (Warmer/Mellower)
    harmonics = [
        (1.0, 1.0),   # Fundamental
        (2.0, 0.4),   # 2nd harmonic (octave)
        (3.0, 0.2),   # 3rd (fifth)
        (4.0, 0.1),   # 4th (2 octaves)
        (5.0, 0.05),  # 5th (3rd major)
    ]
    
    for i in range(n_samples):
        t = i / sample_rate
        
        # Master volume envelope (ADSR-like)
        if t < 0.01:
            # Quick attack
            master_envelope = t / 0.01
        else:
            # Exponential decay, slightly longer sustain
            master_envelope = math.exp(-2.5 * (t - 0.01))
            
        sample_val = 0.0
        
        for h_mult, h_amp in harmonics:
            # Higher harmonics decay faster
            harmonic_decay = math.exp(-1.5 * h_mult * t) 
            
            wave_component = math.sin(2 * math.pi * freq * h_mult * t)
            sample_val += wave_component * h_amp * harmonic_decay
            
        samples.append(sample_val * master_envelope)
        
    return samples

# ... (save_wav function remains same) ...

# Generate Ding (C5 = 523.25 Hz, mellower)
print("Generating piano-style ding.wav...")
ding_samples = generate_piano_note(523.25, 1.5)
save_wav('assets/sounds/ding.wav', ding_samples)
print("Done.")
