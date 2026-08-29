For complete documentation see [Audio Analysis](https://fourms.github.io/MGT-python/user-guide/audio-analysis/) on the docs site.

---

Sound can be looked at too. A waveform shows how loud the recording is from moment to
moment, which for a dance session mostly means footsteps, breath, music and talk. A
spectrogram adds what the sound is made of—low rumble at the bottom, hiss and
consonants at the top—so a drum hit and a spoken word, equally loud, look nothing
alike. These methods draw sound so it can sit on the same page as the movement.

Audio analysis methods work on both `mv.audio` (from an `MgVideo`) and `MgAudio` (for audio-only files). All methods return an `MgFigure`.

## Available methods

- `waveform()`—amplitude over time; `colored=True` for spectral-centroid colouring
- `spectrogram()`—mel spectrogram
- `tempogram()`—tempo over time; drawn with a colorbar and the estimated tempo shown in the title (e.g. `… estimated tempo = 112.3 BPM`)
- `mfcc()`—Mel-frequency cepstral coefficients (timbre)
- `tempo()`—tempo + beat tracking (beat times, inter-beat intervals, regularity)
- `beat_statistics()`—circular statistics of beat-timing consistency. On an `MgVideo` this defaults to `source='motion'` (the movement rhythm); pass `source='audio'` for the audio track. `video.audio.beat_statistics()` always analyses audio.
- `chromagram()`—energy mapped onto the 12 pitch classes (CQT/STFT/CENS)
- `hpss()`—Harmonic Percussive Source Separation; `residual=True` for a third component
- `ssm()`—Self-Similarity Matrix; features: `'spectrogram'`, `'chromagram'`, `'tempogram'`
- `descriptors()`—RMS energy, spectral flatness, centroid, bandwidth, rolloff; `save_data=True` to export the time series

Related: `MgVideo.sonomotiongram()` turns a motiongram back into sound (returns an `MgAudio`).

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
