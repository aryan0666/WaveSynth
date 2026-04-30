# 🎛️ WaveSynth

An interactive synthesizer built in Godot 4 for the Creative Coding module at TU Dublin.

## Demo Video

[![WaveSynth Demo](https://img.youtube.com/vi/07hEstlcAss/0.jpg)](https://www.youtube.com/watch?v=07hEstlcAss)

## What is it?

WaveSynth is a real-time sound synthesizer that lets you generate and shape sound using different wave types, sliders, and your keyboard. It visualizes the audio live with a 64-bar frequency display that reacts to and shifts colour based on the sound being played.


### Keyboard (Piano Layout)
Play notes by pressing keys — the layout mirrors a real piano keyboard:

```
W  E     T  Y  U     O  P     ← black keys (sharps)
A  S  D  F  G  H  J  K  L     ← white keys
C  D  E  F  G  A  B  C  D     ← note names
```

- Press a key to start playing that note instantly
- Hold multiple keys — it tracks them and falls back correctly on release
- No need to press Play first — keys trigger the audio directly

### Sliders
| Frequency | Changes the pitch from 80Hz up to 1200Hz |
| Volume | Controls how loud the output is |
| Detune | Shifts the pitch in cents for a detuned/chorus effect |

### Wave Types
Switch between four waveforms using the dropdown — each sounds different:
- **Sine** — smooth and pure
- **Square** — buzzy and harsh
- **Triangle** — softer than square, brighter than sine
- **Sawtooth** — bright and cutting

### Play Button
Toggle continuous sound on/off. Can be used alongside keyboard input for drone notes.

## Computational Elements

- Sound generated entirely from mathematical wave functions using Godot's `AudioStreamGenerator` — no pre-recorded audio
- Four waveform algorithms: sine, square, triangle, and sawtooth
- Detune implemented using logarithmic cent-based pitch calculation 
- 64-bar live audio visualizer driven by a sample buffer updated every frame
- Polyphonic key tracking — holds a stack of pressed keys and falls back on release
- Colour of visualizer shifts dynamically based on current frequency using HSV colour space


## Built With

- Godot 4 — game engine / audio engine
- GDScript — scripting language
- `AudioStreamGenerator` — real-time audio synthesis
