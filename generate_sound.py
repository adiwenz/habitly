import wave
import math
import struct
import os

def generate_ding(filename, duration=1.0, freq=1046.50, sample_rate=44100):
    # Ensure directory exists
    os.makedirs(os.path.dirname(filename), exist_ok=True)
    
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)  # Mono
        wav_file.setsampwidth(2)  # 2 bytes per sample (16-bit PCM)
        wav_file.setframerate(sample_rate)
        
        n_samples = int(duration * sample_rate)
        
        for i in range(n_samples):
            t = i / sample_rate
            
            # Envelope: fast attack, exponential decay
            if t < 0.05:
                envelope = t / 0.05
            else:
                envelope = math.exp(-5 * (t - 0.05))
            
            # Sound: Fundamental + Harmonics
            value = (
                1.0 * math.sin(2 * math.pi * freq * t) +
                0.5 * math.sin(2 * math.pi * (freq * 2) * t) + 
                0.25 * math.sin(2 * math.pi * (freq * 3) * t)
            )
            
            # Normalize and scale to 16-bit integer range
            # Max amplitude of value is roughly 1 + 0.5 + 0.25 = 1.75
            # We want to stay within -32767 to 32767
            
            sample = int((value / 1.75) * envelope * 32767.0)
            
            # Clamp just in case
            sample = max((min(sample, 32767), -32768))
            
            wav_file.writeframes(struct.pack('h', sample))

print("Generating ding.wav...")
generate_ding('assets/sounds/ding.wav')
print("Done.")
