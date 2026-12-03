Not everything arrives as a video. A motion-capture system gives positions, an
accelerometer gives motion, a force plate gives sway, and all of them are just
columns of numbers over time. The functions here work directly on such numbers—how
much motion, what the audio features are, how a standing body sways—so the same
analysis serves whatever measurement device produced the data.

Plain numpy/scipy signal-level toolkits for sound–movement–body analysis. No `MgVideo`/`MgAudio` object is required, just numpy arrays: position, pose and accelerometer trajectories, waveforms, sway paths, physiological waveforms. This page covers three toolkits used across the *ro*, *still standing*, Westney-comparisons and cymbal-comparison studies (Jensenius): quantity of motion, audio features, and posturography with physiology, plus a numpy-level motiongram helper. The functions that read motion-capture files into such arrays, `read_qtm_tsv()` and `compare_modality_envelopes()`, are covered on [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture).

Two of the three live in [micromotion](https://github.com/fourMs/micromotion) and are re-exported by MGT. Where that is the case this page names the functions and says what they are for; the signatures, defaults and return values are documented once, in micromotion, so the two cannot drift apart.

---

## Quantity of motion (`micromotion.qom`, re-exported as `musicalgestures._qom`)

Quantity-of-motion (QoM) signal cores for position, pose-landmark and accelerometer data, shared by the *stillstanding* and Westney-comparisons studies. They live in `micromotion` and are re-exported by MGT, so `import musicalgestures as mg` reaches them; new code should import from `micromotion` directly.

Reference documentation, including the band each function uses and what it returns: <https://fourms.github.io/micromotion/>. The default band is `micromotion.BAND` (0.2–5 Hz).

- `band_limited_qom()`: band-limited QoM from a position trajectory: band-pass filter, then per-frame speed. Switches to a decimate-and-SOS regime for very low bands, such as 0.1–0.5 Hz postural sway, where a direct high-order band-pass is fragile. Returns `(speed, fs_out)`.
- `accel_to_speed()`: integrated speed from a 3-axis accelerometer, the *stillstanding* study's "corpus method": high-pass, integrate, then high-pass again to kill drift.
- `group_qom()`: mean band-limited QoM and mean speed envelope over a group of markers or landmarks, for example head, shoulders, arms. Returns `(qom, speed, fs_out)`.
- `pose_qom()`: `group_qom()` tuned for 2-D MediaPipe pose landmarks in px/s, with a band that avoids landmark jitter. For extracting the landmarks themselves see [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture).
- `body_scale()`: median torso length, the shoulder-to-hip midpoint distance, as a body-size scale for framing-invariant comparisons.
- `normalized_qom()`: pose QoM divided by `body_scale()`, in body-lengths per second, so it is invariant to camera framing and zoom.
- `grid_qom()`: spatial-grid QoM from a stack of grayscale frames: thresholded inter-frame difference averaged per grid cell. Returns per-cell time series plus a mean-motion heatmap, for audience-region motion mapping.
- `envelope()`: Savitzky-Golay-smoothed, optionally z-scored envelope, for comparing motion and audio envelopes on a common scale.
- `bin_series()`: mean of consecutive, non-overlapping bins, for example a per-second QoM envelope from a per-frame speed series.

![grid_qom on dancer.avi: per-cell quantity of motion on a 6×4 grid, overlaid on the video as a heatmap that follows the dancer's movement](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/grid_qom.gif)

### The trap: averaging the raw acceleration magnitude

The high-pass inside `accel_to_speed()` is not a refinement, and skipping it does not give a rougher answer. It gives a different quantity.

A stationary accelerometer reads 1 g, because gravity is an acceleration and the sensor cannot tell it from any other. The time-average of the raw vector norm is therefore 1 g plus a small motion term, and between people it varies mostly by how each device happens to be calibrated. Nor is it a measure of tilt, which is the usual second guess: the norm of a vector does not change when the vector is rotated, so a sensor tilted by any angle still reads exactly 1 g while it is still.

What that costs, measured on a standstill competition with 56 entrants ranked on the mean of the raw norm from head-worn accelerometers:

- Eleven of the 56 scored below 1 g, the lowest by 9.3 per cent. A correctly calibrated sensor held still cannot do that, since gravity is a floor and motion can only add to it. The whole field spanned 0.907 to 1.139 g, a range of 25 per cent of its own smallest value.
- Against band-limited quantity of motion from the same recordings, the score correlated at rho = 0.16, p = 0.25. Real motion over the same field spanned a factor of 7.8, from 6.07 to 47.46 mm/s, so there was plenty to correlate with.
- Grouped by which of the eight sensor units a competitor wore, the score separated the groups at H = 48.1, p = 3.4e-08. Band-limited motion did not, H = 6.8, p = 0.45. The event ranked its measurement devices.
- Rescoring on motion moves 40 of the 56 by more than ten places, the largest by 53, and shares nobody with the original podium.

Any of `accel_to_speed()`, `band_limited_qom()`, subtracting the mean, or working in the velocity domain avoids this, and none of them is more work than taking an average. Where the units of a file are unknown, `micromotion.identify_acceleration_unit()` reads them off the same gravity constant.

Two habits generalise past accelerometers. A sensor's own constant offset survives every average, and no rank statistic will complain about it, so check that a score's range is physically possible before asking whether it is interesting. And where a measure separates devices better than it separates people, it is a measure of the devices.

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

## Motiongram data (`_motionanalysis`)

`motiongram_data(frames, orientation='vertical', frame_diff=True, normalize=True)` computes a motiongram as a plain numpy array from a stack of grayscale frames, and is implemented in MGT itself. `orientation='vertical'` collapses each frame to its per-row mean, giving image row against time, which suits an up-and-down path such as a mallet's approach and rebound. `orientation='horizontal'` collapses each frame to its per-column mean instead, giving image column against time for side-to-side motion. It is the numpy-level counterpart of the rendered motiongrams on [Video-based Processes](4-‐-Video‐based-Processes). Use it when you want the motiongram as data rather than as an image, for example to feed `grid_qom()` or a peak-picker.

![motiongram_data of dancer.avi building up over time, first with orientation='horizontal' (image column vs time), then the 'vertical' variant (image row vs time)](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motiongram_orientation.gif)

---

## Audio feature extraction (`_audiofeatures`)

Scipy-only audio feature extraction for sound–movement analysis, and the one toolkit on this page implemented in MGT itself. These are plain functions on a mono waveform (`y`, `sr`) with no dependency on librosa. They complement the librosa-based, figure-producing `MgAudio` methods on the [Audio Analysis](9-‐-Audio‐based-Processes) page with lightweight numeric outputs. All onset detectors use the canonical peak-picker `pick_peaks()`, described on [Pulse, Cycles and Alignment](11-‐-Pulse,-Cycles-and-Alignment).

### Available functions

- `rms_envelope(y, sr, window=0.02)`: RMS energy envelope over consecutive, non-overlapping windows. Returns `(env, rate)`.
- `spectral_flux(y, sr, nperseg=2048, noverlap=1536)`: spectral-flux onset-detection function: positive first difference of STFT magnitude, summed over frequency. Returns `(flux, times)`.
- `spectral_flux_onsets(y, sr, nperseg=2048, noverlap=1536, threshold=None, min_interval=0.05)`: onset times from `spectral_flux()`, peak-picked; threshold defaults to mean + 1 SD of the flux.
- `energy_onsets(y, sr, window=0.02, rel_threshold=0.15, min_interval=0.06)`: onset times from the RMS envelope's half-wave-rectified first difference. Reliable for discrete strokes; over-fragments sustained rolls and tremolo.
- `t60_backward_decay(y, sr, window=0.02, spans=((-5, -35), (-5, -25)), rerise_db=6.0)`: T60-style reverberation time by an ISO-3382-inspired level-span regression on the RMS envelope, with no Schroeder backward integration. Returns `(t60, span)`.
- `attack_spectral_centroid(y, sr, attack=0.12, nperseg=2048, hop=512, window=0.02)`: energy-weighted mean spectral centroid over the first `attack` seconds after the RMS-envelope peak, which discriminates strike placement and damping.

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

Posturography (sway) and physiology signal features from the *still standing* study. These operate on plain arrays, a centre-of-pressure or marker path, a respiration waveform, with no study-specific loaders or axis conventions. They live in `micromotion` and are re-exported as `musicalgestures._posture` and `musicalgestures._physio`. Signatures, defaults and return values: <https://fourms.github.io/micromotion/>.

### Posturography (`micromotion.balance`)

Three families of measures on a 2-D sway path, or a 1-D projection of one:

- Sway amount and geometry: `cop_sway_metrics()` computes path length and rate, 95% confidence-ellipse area, ML/AP ranges, SDs and their ratios, and mean sway frequency per axis. `confidence_ellipse_area()` and `convex_hull_area()` give standalone area measures.
- Control dynamics and complexity: `stabilogram_diffusion()` is the Collins-De Luca SDA, returning short- and long-term Hurst exponents plus a crossover time. `dfa()` is the detrended-fluctuation-analysis exponent, `sample_entropy()` measures regularity and predictability, `spectral_edges()` gives the median and 95% spectral-edge frequency, `sway_texture()` gives frozen fraction and burst rate, and `principal_axis_projection()` is the 1-D PCA reduction that feeds the rest.
- Direction and extent: `sway_orientation()` gives the principal sway-axis angle and anisotropy, `axial_rayleigh()` is a Rayleigh test for a shared preferred sway axis across sessions, and `spatial_extent()` gives dispersion radius, confidence-ellipsoid volume and drift ratio.

![cop_sway_metrics on a synthetic centre-of-pressure path: the sway trajectory draws itself, then the 95% confidence ellipse, principal sway axis and summary metrics appear](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/posturography.gif)

### Physiology (`micromotion.physio`)

- `respiration_rate()`: windowed breathing rate in breaths per minute, via band-pass plus a per-window Welch spectral peak. Returns `{"rate_bpm", "times_s", "median_bpm"}`.
- `spectral_band_fractions()`: fraction of a signal's Welch power in each caller-supplied named band, relative to a total band. This is the generic cardiorespiratory QoM-artifact diagnostic, with no built-in dependence on a particular sensor.

### Quick example

```python
import musicalgestures as mg

# Centre-of-pressure sway metrics, xy shape (T, 2) = [ML, AP], 50 Hz
metrics = mg.cop_sway_metrics(cop_xy, fs=50.0)
print(metrics['path_len'], metrics['area95'], metrics['ap_ml_sd_ratio'])
sda = mg.stabilogram_diffusion(cop_xy, fs=50.0)
alpha = mg.dfa(mg.principal_axis_projection(cop_xy))

# Breathing rate from a chest-belt waveform, 25 Hz
resp = mg.respiration_rate(breathing_waveform, fs=25.0)

# How much of a chest-accelerometer QoM signal is cardiac vs. respiration artifact
fractions = mg.spectral_band_fractions(
    chest_qom, fs=25.0, bands={"cardiac": (0.9, 1.3), "resp": (0.12, 0.5)})
```

## Provenance

QoM, from the *stillstanding* and Westney-comparisons studies (Jensenius). `band_limited_qom()` is the shared band-limited QoM core for mocap markers (mm), MediaPipe landmarks (px) and slow postural sway across both studies. `accel_to_speed()` is the *stillstanding* study's chest-accelerometer corpus method. `body_scale()` and `normalized_qom()` come from the Westney-comparisons study's framing-invariant with-and-without-audience comparison of a pianist's motion, and `grid_qom()` from its audience-region motion mapping in a concert hall.

Audio features, from the cymbal-comparison and Westney-comparisons studies (Jensenius). `rms_envelope()`, `energy_onsets()`, `t60_backward_decay()` and `attack_spectral_centroid()` follow the cymbal-comparison paper's method descriptions, and their numeric defaults are provisional, to be tuned per dataset. `spectral_flux()` and `spectral_flux_onsets()` come from the Westney-comparisons study.

Posturography and physiology, from the *still standing* study (Jensenius): micromotion analyses of the international standstill championships and related datasets, covering balance, sway dynamics, sway texture, sway direction and spatial range, plus the Deichman and Equivital respiration and cardiorespiratory-artifact analyses. The from-scratch SDA, DFA and sample-entropy implementations are validated against known-answer synthetic signals in the test suite.

## API docs

- [micromotion documentation](https://fourms.github.io/micromotion/) · [wiki](https://github.com/fourMs/micromotion/wiki): the reference for the QoM, posturography and physiology functions
- [`_audiofeatures` API reference](https://fourms.github.io/MGT-python/musicalgestures/_audiofeatures/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_audiofeatures.py)
- [`_motionanalysis` API reference](https://fourms.github.io/MGT-python/musicalgestures/_motionanalysis/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_motionanalysis.py)

## Reference

For the task-reference summary of these functions see the [Sound–Movement Analysis Toolkit](https://fourms.github.io/MGT-python/user-guide/sound-movement-toolkit/) on the docs site.
