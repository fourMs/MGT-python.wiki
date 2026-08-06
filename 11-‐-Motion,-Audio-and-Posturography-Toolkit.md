Plain numpy/scipy signal-level toolkits for sound–motion–body analysis. No `MgVideo`/`MgAudio` object is required, just numpy arrays: position, pose and accelerometer trajectories, waveforms, sway paths, physiological waveforms. This page covers three toolkits used across the *ro*, *still standing*, Westney-comparisons and cymbal-comparison studies (Jensenius): quantity of motion, audio features, and posturography with physiology.

Two of the three live in [micromotion](https://github.com/fourMs/micromotion) and are re-exported by MGT. Where that is the case this page names the functions and says what they are for; the signatures, defaults and return values are documented once, in micromotion, so the two cannot drift apart.

---

## Quantity of motion (`micromotion.qom`, re-exported as `musicalgestures._qom`)

Quantity-of-motion (QoM) signal cores for position, pose-landmark and accelerometer data. These are the unified cores behind band-limited QoM in the *stillstanding* and Westney-comparisons studies. They moved out of MGT into `micromotion` on 2026-07-29 so that one implementation exists rather than two. Behaviour is unchanged and `import musicalgestures as mg` still reaches them, but new code should import from `micromotion` directly.

Reference documentation, including the band each function uses and what it returns: <https://fourms.github.io/micromotion/>. The default band is `micromotion.BAND`, currently 0.2–5 Hz.

- `band_limited_qom()` — band-limited QoM from a position trajectory: band-pass filter, then per-frame speed. Switches to a decimate-and-SOS regime for very low bands, such as 0.1–0.5 Hz postural sway, where a direct high-order band-pass is fragile. Returns `(speed, fs_out)`.
- `accel_to_speed()` — integrated speed from a 3-axis accelerometer, the *stillstanding* study's "corpus method": high-pass, integrate, then high-pass again to kill drift.
- `group_qom()` — mean band-limited QoM and mean speed envelope over a group of markers or landmarks, for example head, shoulders, arms. Returns `(qom, speed, fs_out)`.
- `pose_qom()` — `group_qom()` tuned for 2-D MediaPipe pose landmarks in px/s, with a band that avoids landmark jitter. For extracting the landmarks themselves see [Pose and Motion Capture](12-‐-Pose-and-Motion-Capture).
- `body_scale()` — median torso length, the shoulder-to-hip midpoint distance, as a body-size scale for framing-invariant comparisons.
- `normalized_qom()` — pose QoM divided by `body_scale()`, in body-lengths per second, so it is invariant to camera framing and zoom.
- `grid_qom()` — spatial-grid QoM from a stack of grayscale frames: thresholded inter-frame difference averaged per grid cell. Returns per-cell time series plus a mean-motion heatmap, for audience-region motion mapping.
- `envelope()` — Savitzky-Golay-smoothed, optionally z-scored envelope, for comparing motion and audio envelopes on a common scale.
- `bin_series()` — mean of consecutive, non-overlapping bins, for example a per-second QoM envelope from a per-frame speed series.

### Quick example

```python
import musicalgestures as mg

# Body-scale-normalised pose QoM from MediaPipe landmarks (N, 33, 2), fps=30
qom, speed, fs_out = mg.normalized_qom(landmarks, fs=30.0)

# Band-limited QoM from a single marker's mocap trajectory (N, 3), 100 Hz
sway_speed, fs_out = mg.band_limited_qom(marker_xyz, fs=100.0, lo=0.1, hi=0.5)

# Per-second envelope for cross-modality comparison
env = mg.bin_series(sway_speed, fs_out, bin_s=1.0)
```

---

## Audio feature extraction (`_audiofeatures`)

Scipy-only audio feature extraction for sound–motion analysis, and the one toolkit on this page that MGT still owns. These are plain functions on a mono waveform (`y`, `sr`) with no dependency on librosa. They complement the librosa-based, figure-producing `MgAudio` methods on the [Audio Analysis](5-‐-Audio‐based-Processes) page with lightweight numeric outputs. All onset detectors use the canonical peak-picker `pick_peaks()`, described on [Pulse, Cycles and Alignment](10-‐-Pulse,-Cycles-and-Alignment).

### Available functions

- `rms_envelope(y, sr, window=0.02)` — RMS energy envelope over consecutive, non-overlapping windows. Returns `(env, rate)`.
- `spectral_flux(y, sr, nperseg=2048, noverlap=1536)` — spectral-flux onset-detection function: positive first difference of STFT magnitude, summed over frequency. Returns `(flux, times)`.
- `spectral_flux_onsets(y, sr, nperseg=2048, noverlap=1536, threshold=None, min_interval=0.05)` — onset times from `spectral_flux()`, peak-picked; threshold defaults to mean + 1 SD of the flux.
- `energy_onsets(y, sr, window=0.02, rel_threshold=0.15, min_interval=0.06)` — onset times from the RMS envelope's half-wave-rectified first difference. Reliable for discrete strokes; over-fragments sustained rolls and tremolo.
- `t60_backward_decay(y, sr, window=0.02, spans=((-5, -35), (-5, -25)), rerise_db=6.0)` — T60-style reverberation time by an ISO-3382-inspired level-span regression on the RMS envelope, with no Schroeder backward integration. Returns `(t60, span)`.
- `attack_spectral_centroid(y, sr, attack=0.12, nperseg=2048, hop=512, window=0.02)` — energy-weighted mean spectral centroid over the first `attack` seconds after the RMS-envelope peak, which discriminates strike placement and damping.

### Quick example

```python
import musicalgestures as mg
import soundfile as sf

y, sr = sf.read('/path/to/strike.wav')

onsets = mg.energy_onsets(y, sr, rel_threshold=0.15, min_interval=0.06)
t60, span = mg.t60_backward_decay(y, sr)
centroid = mg.attack_spectral_centroid(y, sr)
```

---

## Posturography and physiology (`micromotion.balance` / `micromotion.physio`)

Posturography (sway) and physiology signal features ported from the *still standing* study. These operate on plain arrays, a centre-of-pressure or marker path, a respiration waveform, with no study-specific loaders or axis conventions. They moved to `micromotion` on the same date as the QoM cores and are re-exported here as `musicalgestures._posture` and `musicalgestures._physio`. Signatures, defaults and return values: <https://fourms.github.io/micromotion/>.

### Posturography (`micromotion.balance`)

Three families of measures on a 2-D sway path, or a 1-D projection of one:

- Sway amount and geometry — `cop_sway_metrics()` computes path length and rate, 95% confidence-ellipse area, ML/AP ranges and SDs, and mean sway frequency. `confidence_ellipse_area()` and `convex_hull_area()` give standalone area measures.
- Control dynamics and complexity — `stabilogram_diffusion()` is the Collins-De Luca SDA, returning short- and long-term Hurst exponents plus a crossover time. `dfa()` is the detrended-fluctuation-analysis exponent, `sample_entropy()` measures regularity and predictability, `spectral_edges()` gives the median and 95% spectral-edge frequency, `sway_texture()` gives frozen fraction and burst rate, and `principal_axis_projection()` is the 1-D PCA reduction that feeds the rest.
- Direction and extent — `sway_orientation()` gives the principal sway-axis angle and anisotropy, `axial_rayleigh()` is a Rayleigh test for a shared preferred sway axis across sessions, and `spatial_extent()` gives dispersion radius, confidence-ellipsoid volume and drift ratio.

### Physiology (`micromotion.physio`)

- `respiration_rate()` — windowed breathing rate in breaths per minute, via band-pass plus a per-window Welch spectral peak. Returns `{"rate_bpm", "times_s", "median_bpm"}`.
- `spectral_band_fractions()` — fraction of a signal's Welch power in each caller-supplied named band, relative to a total band. This is the generic cardiorespiratory QoM-artifact diagnostic, with no built-in dependence on a particular sensor.

### Quick example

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

QoM, from the *stillstanding* and Westney-comparisons studies (Jensenius). `band_limited_qom()` unifies the band-limited QoM cores used on mocap markers (mm), MediaPipe landmarks (px) and slow postural sway across both studies. `accel_to_speed()` is the *stillstanding* study's chest-accelerometer corpus method. `body_scale()` and `normalized_qom()` come from the Westney-comparisons study's framing-invariant with-and-without-audience comparison of a pianist's motion, and `grid_qom()` from its audience-region motion mapping in a concert hall.

Audio features, from the cymbal-comparison and Westney-comparisons studies (Jensenius). `rms_envelope()`, `energy_onsets()`, `t60_backward_decay()` and `attack_spectral_centroid()` reimplement the cymbal-comparison paper's method descriptions, and their numeric defaults are PROVISIONAL, to be tuned per dataset. `spectral_flux()` and `spectral_flux_onsets()` come from the Westney-comparisons study.

Posturography and physiology, from the *still standing* study (Jensenius): micromotion analyses of the international standstill championships and related datasets, covering balance, sway dynamics, sway texture, sway direction and spatial range, plus the Deichman and Equivital respiration and cardiorespiratory-artifact analyses. The from-scratch SDA, DFA and sample-entropy implementations are validated against known-answer synthetic signals in the test suite.

## API docs

- [micromotion documentation](https://fourms.github.io/micromotion/) · [wiki](https://github.com/fourMs/micromotion/wiki) — the reference for the QoM, posturography and physiology functions
- [`_audiofeatures` API reference](https://fourms.github.io/MGT-python/musicalgestures/_audiofeatures/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_audiofeatures.py)
