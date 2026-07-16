Plain numpy/scipy functions computing quantity-of-motion (QoM) signal cores from position, pose-landmark and accelerometer data. These are the unified signal cores behind band-limited QoM used across the *stillstanding* and Westney-comparisons studies — call them directly on marker/landmark trajectories or accelerometer arrays; no `MgVideo` object is required.

---

## Available functions

- `band_limited_qom(pos, fs, lo=0.3, hi=15.0, order=4, auto_decimate=True)` — band-limited quantity of motion from a position trajectory: band-pass filter then per-frame speed. Automatically switches to a decimate+SOS regime for very low bands (e.g. 0.1–0.5 Hz postural sway) where a direct high-order band-pass would be fragile. Returns `(speed, fs_out)`.
- `accel_to_speed(acc, fs, highpass=0.3, order=2, normalize_gravity=False)` — integrated speed from a 3-axis accelerometer (the *stillstanding* study's "corpus method"): high-pass, integrate, high-pass again to kill drift.
- `group_qom(points, fs, lo=0.3, hi=15.0, **kwargs)` — mean band-limited QoM (and mean speed envelope) over a group of markers/landmarks, e.g. head, shoulders, arms. Returns `(qom, speed, fs_out)`.
- `pose_qom(landmarks, fs, lo=0.3, hi=5.0, **kwargs)` — `group_qom()` tuned for 2-D MediaPipe pose landmarks (px/s), with a band that avoids landmark jitter.
- `body_scale(landmarks, upper=(11, 12), lower=(23, 24))` — median torso length (shoulder-to-hip midpoint distance) as a body-size scale, for framing-invariant comparisons.
- `normalized_qom(landmarks, fs, scale=None, lo=0.3, hi=5.0, ...)` — pose QoM divided by `body_scale()` (body-lengths per second) — invariant to camera framing/zoom.
- `grid_qom(frames, grid=(6, 4), region=(0.0, 1.0, 0.0, 1.0), threshold=8.0)` — spatial-grid QoM from a stack of grayscale frames: thresholded inter-frame difference averaged per grid cell; returns per-cell time series plus a mean-motion heatmap (audience-region motion mapping).
- `envelope(x, fs, smooth=1.0, normalize=True)` — Savitzky-Golay-smoothed, optionally z-scored envelope, for comparing motion/audio envelopes on a common scale.
- `bin_series(x, fs, bin_s=1.0)` — mean of consecutive, non-overlapping bins (e.g. a per-second QoM envelope from a per-frame speed series).

## Quick example

```python
import musicalgestures as mg

# Body-scale-normalised pose QoM from MediaPipe landmarks (N, 33, 2), fps=30
qom, speed, fs_out = mg.normalized_qom(landmarks, fs=30.0)

# Band-limited QoM from a single marker's mocap trajectory (N, 3), 100 Hz
sway_speed, fs_out = mg.band_limited_qom(marker_xyz, fs=100.0, lo=0.1, hi=0.5)

# Per-second envelope for cross-modality comparison
env = mg.bin_series(sway_speed, fs_out, bin_s=1.0)
```

## Provenance

Sources: *stillstanding* study and Westney-comparisons study (Jensenius). `band_limited_qom()` unifies the band-limited QoM cores used on mocap markers (mm), MediaPipe landmarks (px) and slow postural sway across both studies; `accel_to_speed()` is the *stillstanding* study's chest-accelerometer "corpus method"; `body_scale()`/`normalized_qom()` come from the Westney-comparisons study's framing-invariant with/without-audience comparison of a pianist's motion; `grid_qom()` is the Westney-comparisons study's audience-region motion mapping in a concert hall.

## API docs

[`_qom` API reference](https://fourms.github.io/MGT-python/musicalgestures/_qom/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_qom.py)
