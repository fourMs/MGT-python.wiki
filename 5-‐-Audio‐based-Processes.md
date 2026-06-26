For complete documentation see **[Audio Analysis](https://fourms.github.io/MGT-python/user-guide/audio-analysis/)** on the docs site.

---

Audio analysis methods work on both `mv.audio` (from an `MgVideo`) and `MgAudio` (for audio-only files). All methods return an `MgFigure`.

## Available methods

- `waveform()` — amplitude over time; `colored=True` for spectral-centroid colouring
- `spectrogram()` — mel spectrogram
- `tempogram()` — tempo over time
- `hpss()` — Harmonic Percussive Source Separation; `residual=True` for a third component
- `ssm()` — Self-Similarity Matrix; features: `'spectrogram'`, `'chromagram'`, `'tempogram'`
- `descriptors()` — RMS energy, spectral flatness, centroid, bandwidth, rolloff

## Quick example

```python
import musicalgestures as mg

# From a video
mv = mg.MgVideo('/path/to/video.avi')
mv.audio.waveform().show()
mv.audio.spectrogram().show()
mv.audio.descriptors().show()

# From an audio file directly
audio = mg.MgAudio('/path/to/audio.mp3')
audio.tempogram().show()
audio.ssm(features='chromagram', cmap='magma').show()
```
