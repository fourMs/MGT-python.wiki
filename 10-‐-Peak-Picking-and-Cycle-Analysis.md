These are plain numpy/scipy functions — call them on any 1-D array (onset-detection functions, quantity-of-motion curves, accelerometer speed, ...). No `MgVideo`/`MgAudio` object is required.

---

`pick_peaks()` is the toolbox's one canonical peak-picker, shared by the pulse, alignment, quantity-of-motion and audio-feature modules. `_pulse` builds on it to segment a stream of stroke onsets into rhythmic cycles and fit an accelerando model — developed for the *ro* ritual's accelerating double-drum-stroke pattern, but applicable to any cyclic, accelerating onset sequence.

## Available functions

- `pick_peaks(x, fs=1.0, smooth=3, rel_threshold=0.5, min_interval=0.3, rel_prominence=0.2, threshold=None, prominence=None)` — adaptive peak-picker: optional moving-average smoothing, a relative/absolute amplitude threshold, a minimum inter-peak interval, and an optional prominence gate. Returns integer sample indices.
- `group_strokes(onset_times, max_strokes=4, ...)` — segment stroke onsets into per-cycle stroke groups by dynamic-programming over candidate segmentations (size, within-gap, ordering and accelerando priors). Returns a list of onset-time groups.
- `segment_cycles(onset_times, event_times=None, **kwargs)` — like `group_strokes()` but returns `Cycle` objects, each optionally carrying a secondary event (e.g. a shout) that falls inside the cycle.
- `Cycle` — dataclass for one rhythmic cycle (`index`, `strokes`, `event`); properties `t_start`, `n_strokes`, `stroke_gap`.
- `cycle_table(cycles, clip_id="", context="")` — tabulate per-cycle metrics (`t`, `ioi`, `n_strokes`, `stroke_gap`, `event`, `stroke_event_ioi`) into a `pandas.DataFrame`.
- `fit_accelerando(times, iois)` — least-squares fit of `IOI(t) = ioi0 * 2**(-t / t_double)`; returns `(ioi0, t_double, r2)`.
- `motion_onsets(motion, fs, min_interval=0.25, smooth_cutoff=8.0)` — onset times of the steepest sustained rises in a motion signal (low-pass, differentiate, peak-pick).

## Quick example

```python
import musicalgestures as mg
import numpy as np

# Stroke onsets from an accelerating double-stroke pattern (e.g. drum strokes)
onset_times = np.array([0.0, 0.30, 2.0, 2.28, 3.7, 3.95, 5.0, 5.20])

cycles = mg.segment_cycles(onset_times)
table = mg.cycle_table(cycles, clip_id="take01", context="ro")
ioi0, t_double, r2 = mg.fit_accelerando(table["t"].to_numpy(), table["ioi"].to_numpy())

# Peak-pick a quantity-of-motion curve
idx = mg.pick_peaks(qom_curve, fs=30.0, rel_threshold=0.4, min_interval=0.2)
onset_times_motion = mg.motion_onsets(qom_curve, fs=30.0)
```

## Provenance

`pick_peaks()` reimplements the cymbal-comparison study's (Jensenius) peak-picking convention and also subsumes the peak-picking conventions used in the Westney-comparisons and *ro* studies; its defaults are PROVISIONAL (the source study's own reported values vary by signal type — see the function docstring). The rest of `_pulse` — stroke grouping, cycle tables, the accelerando fit and motion onsets — implements the *ro* study's (Jensenius) analysis of the accelerating *ro* ritual's drum-stroke cycles and their coupling to body motion.

## API docs

- [`_peaks` API reference](https://fourms.github.io/MGT-python/musicalgestures/_peaks/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_peaks.py)
- [`_pulse` API reference](https://fourms.github.io/MGT-python/musicalgestures/_pulse/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_pulse.py)
