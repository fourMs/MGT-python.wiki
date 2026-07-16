Pure numpy/scipy posturography (sway) and physiology signal features ported from the *still standing* study. These operate on plain arrays (a centre-of-pressure/marker path, a respiration waveform, ...) — no study-specific loaders or axis conventions.

---

## Posturography (`_posture`)

Three families of measures on a 2-D sway path (or 1-D projection of one):

- **Sway amount / geometry** — `cop_sway_metrics(xy, t=None, fs=None, *, freq_band=(0.1, 5.0), resample_fs=50.0)` computes path length/rate, 95% confidence-ellipse area, ML/AP ranges and SDs, and mean sway frequency; `confidence_ellipse_area(xy, conf=0.95)` and `convex_hull_area(xy)` give standalone area measures.
- **Control dynamics / complexity** — `stabilogram_diffusion(xy, fs, *, short_max_s=0.6, long_min_s=1.5, n_lags=40)` (Collins-De Luca SDA: short/long-term Hurst exponents + crossover time); `dfa(x, *, n_scales=18, min_scale=10)` (detrended fluctuation analysis exponent); `sample_entropy(x, m=2, r=0.2)` (regularity/predictability); `spectral_edges(x, fs, *, edges=(0.5, 0.95))` (median + 95% spectral-edge frequency); `sway_texture(speed, fs, *, frozen_threshold=2.0)` (frozen fraction + burst rate); `principal_axis_projection(xy)` (1-D PCA reduction feeding the above).
- **Direction / extent** — `sway_orientation(xy)` (principal sway-axis angle + anisotropy); `axial_rayleigh(angles_deg)` (Rayleigh test for a shared preferred sway axis across sessions); `spatial_extent(pos, fs, *, ellipse_conf=0.95, window_s=20.0, vertical_axis=None)` (dispersion radius, confidence-ellipsoid volume, drift ratio).

## Physiology (`_physio`)

- `respiration_rate(waveform, fs, *, band=(0.1, 0.6), window_s=30, step_s=30)` — windowed breathing rate (breaths/min) via band-pass + per-window Welch spectral peak. Returns `{"rate_bpm", "times_s", "median_bpm"}`.
- `spectral_band_fractions(signal, fs, bands, *, total_band=(0.1, 8.0), nperseg_s=20)` — fraction of a signal's Welch power in each caller-supplied named band (e.g. `{"cardiac": (0.9, 1.3), "resp": (0.12, 0.5)}`) relative to `total_band` — the generic "cardiorespiratory QoM artifact" diagnostic, with no built-in dependence on a particular sensor.

## Quick example

```python
import musicalgestures as mg

# Centre-of-pressure sway metrics, xy shape (T, 2) = [ML, AP], 50 Hz
metrics = mg.cop_sway_metrics(cop_xy, fs=50.0)
sda = mg.stabilogram_diffusion(cop_xy, fs=50.0)
alpha = mg.dfa(mg.principal_axis_projection(cop_xy))

# Breathing rate from a chest-belt waveform, 25 Hz
resp = mg.respiration_rate(breathing_waveform, fs=25.0)

# How much of a chest-accelerometer QoM signal is cardiac vs. respiration artifact
fractions = mg.spectral_band_fractions(
    chest_qom, fs=25.0, bands={"cardiac": (0.9, 1.3), "resp": (0.12, 0.5)})
```

## Provenance

Source: *still standing* study (Jensenius) — posturography and micromotion analyses of the international "standstill" championships and related datasets (balance, sway-dynamics, sway-texture, sway-direction and spatial-range reports; Deichman/Equivital respiration and cardiorespiratory-artifact analyses). The from-scratch SDA/DFA/sample-entropy implementations are validated against known-answer synthetic signals in the test suite.

## API docs

- [`_posture` API reference](https://fourms.github.io/MGT-python/musicalgestures/_posture/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_posture.py)
- [`_physio` API reference](https://fourms.github.io/MGT-python/musicalgestures/_physio/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_physio.py)
