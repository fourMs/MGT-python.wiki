Clapping, drumming and stepping all produce a series of moments in time, and rhythm
lives in the gaps between them. The functions on this page work on exactly that: lists
of event times and simple curves, finding the pulse, grouping strokes into cycles, and
measuring whether one stream leads or lags another, movement against sound or one
performer against the other.

Plain numpy/scipy functions for pulse-level analysis of any 1-D signal or event-time array (onset-detection functions, quantity-of-motion curves, accelerometer speed, audio envelopes, ...). No `MgVideo`/`MgAudio` object is required. This page covers two closely related toolkits: peak-picking and cycle analysis (segmenting a stream of onsets into rhythmic cycles) and audio–motion alignment (lead/lag and event-matching between two independently-clocked streams).

---

## Peak picking and cycle analysis (`_peaks` / `_pulse`)

`pick_peaks()` is the toolbox's one canonical peak-picker, shared by the pulse and audio-feature event detectors. Suitable parameter values differ by signal type—hand-acceleration impacts, audio energy onsets and wrist-speed peaks each want their own threshold and interval—so tune to the signal at hand rather than relying on the defaults. The docstring records the provisional per-signal-type values used in the source studies.

`_pulse` builds on `pick_peaks()` to segment a stream of stroke onsets into rhythmic cycles and fit an accelerando model. It was developed for the *ro* ritual's accelerating double-drum-stroke pattern, but applies to any cyclic, accelerating onset sequence.

### Available functions

- `pick_peaks(x, fs=1.0, smooth=3, rel_threshold=0.5, min_interval=0.3, rel_prominence=0.2, threshold=None, prominence=None)`: adaptive peak-picker: optional moving-average smoothing, a relative/absolute amplitude threshold, a minimum inter-peak interval, and an optional prominence gate. Returns integer sample indices.
- `group_strokes(onset_times, max_strokes=4, ...)`: segment stroke onsets into per-cycle stroke groups by dynamic-programming over candidate segmentations, encoding structural priors for accelerating cyclic patterns (a group-size cost, within-group gap plausibility, ordering, and a non-increasing-gap accelerando prior). Returns a list of onset-time groups.
- `segment_cycles(onset_times, event_times=None, kwargs)`: like `group_strokes()` but returns `Cycle` objects, each optionally carrying a secondary event (e.g. a shout) that falls inside the cycle.
- `Cycle`: dataclass for one rhythmic cycle (`index`, `strokes`, `event`); properties `t_start`, `n_strokes`, `stroke_gap`.
- `cycle_table(cycles, clip_id="", context="")`: tabulate per-cycle metrics (`t`, `ioi`, `n_strokes`, `stroke_gap`, `event`, `stroke_event_ioi`) into a `pandas.DataFrame`.
- `fit_accelerando(times, iois)`: least-squares fit of `IOI(t) = ioi0 * 2(-t / t_double)`; returns `(ioi0, t_double, r2)`.
- `motion_onsets(motion, fs, min_interval=0.25, smooth_cutoff=8.0)`: onset times of the steepest sustained rises in a motion signal (low-pass, differentiate, peak-pick).

### Quick example

```python
import musicalgestures as mg
import numpy as np

# Stroke onsets from an accelerating double-stroke pattern (e.g. drum strokes)
onset_times = np.array([0.0, 0.30, 2.0, 2.28, 3.7, 3.95, 5.0, 5.20])

cycles = mg.segment_cycles(onset_times)
table = mg.cycle_table(cycles, clip_id="take01", context="ro")
ioi0, t_double, r2 = mg.fit_accelerando(table["t"].to_numpy(), table["ioi"].to_numpy())
print(f"tempo doubles every {t_double:.1f}s (R²={r2:.2f})")

# Peak-pick a quantity-of-motion curve
idx = mg.pick_peaks(qom_curve, fs=30.0, rel_threshold=0.4, min_interval=0.2)
onset_times_motion = mg.motion_onsets(qom_curve, fs=30.0)
```

![Pulse segmentation: detected onsets are grouped into numbered stroke cycles, and fit_accelerando fits an exponential accelerando to the per-cycle IOIs](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pulse_segmentation.gif)

---

## Audio–motion alignment (`_alignment`)

Lead/lag estimation and event alignment between two independently-clocked streams (e.g. audio onsets vs. motion onsets, or two camera angles). Pass in numpy arrays of envelopes or event times.

### Available functions

- `xcorr_lag(x, y, fs, max_lag=1.5)`: canonical lead/lag estimate between two signals by cross-correlation, searched within ±`max_lag` seconds; returns `(lag, r)`, positive lag = `y` happens after `x`.
- `envelope_lag(x, y, rate, max_lag_s=1.5)`: thin wrapper around `xcorr_lag()` for envelope-to-envelope lags (e.g. voice vs. motion envelope).
- `per_cycle_motion_delta(cycle_starts, motion_times, lookback=0.3)`: for each rhythmic cycle (see [Peak picking and cycle analysis](#peak-picking-and-cycle-analysis-_peaks--_pulse) above), the time of its assigned motion onset minus the cycle start.
- `anchor_and_match(times_a, times_b, anchor_a=None, anchor_b=None, weights_a=None, weights_b=None, window=0.15)`: per-take relative event alignment between two streams with independent clocks: both streams are anchored at their strongest event, then non-anchor events are matched one-to-one within ±`window` seconds. Returns signed offsets (`b` minus `a`).
- `offset_stats(offsets)`: summary statistics (`n`, `median`, `mean`, `std`, `iqr`, `abs_median`, `min`, `max`) of a signed-offset distribution, e.g. from `anchor_and_match()`.
- `sliding_correlation(x, y, fs, window=10.0, step=2.0, min_std=1e-6)`: local (windowed) Pearson correlation profile between two signals, for testing whether globally-uncorrelated streams couple locally.
- `envelope_agreement(signals, fs, smooth=1.0)`: agreement (correlation matrix + mean off-diagonal) among N parallel envelopes, e.g. per-camera-angle motion curves of the same performance.

### Quick example

```python
import musicalgestures as mg

# Lead/lag between an audio onset envelope and a motion envelope
lag, r = mg.xcorr_lag(audio_envelope, motion_envelope, fs=100.0, max_lag=1.5)
print(f"motion lags audio by {lag:.3f}s (r={r:.2f})")

# Relative timing agreement between kinematic impacts and audio onsets
offsets = mg.anchor_and_match(impact_times, audio_onset_times, window=0.15)
stats = mg.offset_stats(offsets)

# Cross-view agreement of five camera angles' motion envelopes
C, mean_r = mg.envelope_agreement([env_cam1, env_cam2, env_cam3, env_cam4, env_cam5], fs=25.0)
```

![xcorr_lag: the motion envelope slides against the audio envelope while the correlation-vs-lag curve fills in; the peak marks the lag that aligns the two](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/alignment_xcorr.gif)

## Provenance

`pick_peaks()` is the shared peak-picking convention of the cymbal-comparison, Westney-comparisons and *ro* studies (Jensenius). The rest of `_pulse`—stroke grouping, cycle tables, the accelerando fit and motion onsets—comes from the *ro* study's analysis of the accelerating ritual's drum-stroke cycles and their coupling to body motion.

`_alignment` gathers the alignment methods of three studies (Jensenius): envelope lag and per-cycle motion-onset delta from the *ro* study (rowing-motion onsets vs. drum cycles); anchor-and-match relative event alignment and offset statistics from the cymbal-comparison study (audio-onset vs. kinematic-impact timing agreement without a common clock); and cross-correlation sync, sliding-window correlation, and N-source envelope agreement from the Westney-comparisons study (cross-view motion-envelope agreement, local motion-loudness correlation).

## API docs

- [`_peaks` API reference](https://fourms.github.io/MGT-python/musicalgestures/_peaks/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_peaks.py)
- [`_pulse` API reference](https://fourms.github.io/MGT-python/musicalgestures/_pulse/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_pulse.py)
- [`_alignment` API reference](https://fourms.github.io/MGT-python/musicalgestures/_alignment/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_alignment.py)

## Reference

For the task-reference summary of these functions see the [Sound–Movement Analysis Toolkit](https://fourms.github.io/MGT-python/user-guide/sound-movement-toolkit/) on the docs site.
