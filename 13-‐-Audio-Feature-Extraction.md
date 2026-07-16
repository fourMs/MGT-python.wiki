Scipy-only audio feature extraction for sound–motion analysis. These are plain functions on a mono waveform (`y`, `sr`) — they complement the librosa-based, figure-producing `MgAudio` methods documented on the [Audio Analysis](5-‐-Audio‐based-Processes) page with lightweight numeric outputs, and have no dependency on librosa. All onset detectors use the canonical peak-picker (`pick_peaks()`, see [Peak Picking and Cycle Analysis](10-‐-Peak-Picking-and-Cycle-Analysis)).

---

## Available functions

- `rms_envelope(y, sr, window=0.02)` — RMS energy envelope over consecutive, non-overlapping windows. Returns `(env, rate)`.
- `spectral_flux(y, sr, nperseg=2048, noverlap=1536)` — spectral-flux onset-detection function: positive first difference of STFT magnitude, summed over frequency. Returns `(flux, times)`.
- `spectral_flux_onsets(y, sr, ..., threshold=None, min_interval=0.05)` — onset times from `spectral_flux()`, peak-picked; threshold defaults to mean + 1 SD of the flux.
- `energy_onsets(y, sr, window=0.02, rel_threshold=0.15, min_interval=0.06)` — onset times from the RMS envelope's half-wave-rectified first difference. Reliable for discrete strokes; over-fragments sustained rolls/tremolo.
- `t60_backward_decay(y, sr, window=0.02, spans=((-5, -35), (-5, -25)), rerise_db=6.0)` — T60-style reverberation time by an ISO-3382-inspired level-span regression on the RMS envelope (no Schroeder backward integration). Returns `(t60, span)`.
- `attack_spectral_centroid(y, sr, attack=0.12, nperseg=2048, hop=512, window=0.02)` — energy-weighted mean spectral centroid over the first `attack` seconds after the RMS-envelope peak (e.g. discriminates strike placement/damping).

## Quick example

```python
import musicalgestures as mg
import soundfile as sf

y, sr = sf.read('/path/to/strike.wav')

onsets = mg.energy_onsets(y, sr, rel_threshold=0.15, min_interval=0.06)
t60, span = mg.t60_backward_decay(y, sr)
centroid = mg.attack_spectral_centroid(y, sr)
```

## Provenance

Sources: cymbal-comparison study and Westney-comparisons study (Jensenius). `rms_envelope()`, `energy_onsets()`, `t60_backward_decay()` and `attack_spectral_centroid()` reimplement the cymbal-comparison paper's method descriptions (their numeric defaults are PROVISIONAL — tune per dataset); `spectral_flux()`/`spectral_flux_onsets()` come from the Westney-comparisons study.

## API docs

[`_audiofeatures` API reference](https://fourms.github.io/MGT-python/musicalgestures/_audiofeatures/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_audiofeatures.py)
