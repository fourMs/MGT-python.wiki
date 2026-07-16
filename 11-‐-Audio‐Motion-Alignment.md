Plain numpy functions for lead/lag estimation and event alignment between two independently-clocked streams (e.g. audio onsets vs. motion onsets, or two camera angles). No `MgVideo`/`MgAudio` object is required — pass in numpy arrays of envelopes or event times.

---

## Available functions

- `xcorr_lag(x, y, fs, max_lag=1.5)` — canonical lead/lag estimate between two signals by cross-correlation, searched within ±`max_lag` seconds; returns `(lag, r)`, positive lag = `y` happens after `x`.
- `envelope_lag(x, y, rate, max_lag_s=1.5)` — thin wrapper around `xcorr_lag()`, kept as the *ro* study's interface for envelope-to-envelope lags (e.g. voice vs. motion envelope).
- `per_cycle_motion_delta(cycle_starts, motion_times, lookback=0.3)` — for each rhythmic cycle (see the [Peak Picking and Cycle Analysis](10-‐-Peak-Picking-and-Cycle-Analysis) page), the time of its assigned motion onset minus the cycle start.
- `anchor_and_match(times_a, times_b, anchor_a=None, anchor_b=None, weights_a=None, weights_b=None, window=0.15)` — per-take relative event alignment between two streams with independent clocks: both streams are anchored at their strongest event, then non-anchor events are matched one-to-one within ±`window` seconds. Returns signed offsets (`b` minus `a`).
- `offset_stats(offsets)` — summary statistics (`n`, `median`, `mean`, `std`, `iqr`, `abs_median`, `min`, `max`) of a signed-offset distribution, e.g. from `anchor_and_match()`.
- `sliding_correlation(x, y, fs, window=10.0, step=2.0, min_std=1e-6)` — local (windowed) Pearson correlation profile between two signals, for testing whether globally-uncorrelated streams couple locally.
- `envelope_agreement(signals, fs, smooth=1.0)` — agreement (correlation matrix + mean off-diagonal) among N parallel envelopes, e.g. per-camera-angle motion curves of the same performance.

## Quick example

```python
import musicalgestures as mg

# Lead/lag between an audio onset envelope and a motion envelope
lag, r = mg.xcorr_lag(audio_envelope, motion_envelope, fs=100.0, max_lag=1.5)

# Relative timing agreement between kinematic impacts and audio onsets
offsets = mg.anchor_and_match(impact_times, audio_onset_times, window=0.15)
stats = mg.offset_stats(offsets)

# Cross-view agreement of five camera angles' motion envelopes
C, mean_r = mg.envelope_agreement([env_cam1, env_cam2, env_cam3, env_cam4, env_cam5], fs=25.0)
```

## Provenance

Unifies the alignment methods of three studies (Jensenius): the *ro* study's envelope-lag and per-cycle motion-onset delta (rowing-gesture onsets vs. drum cycles); the cymbal-comparison study's anchor-and-match relative event alignment and offset statistics (audio-onset vs. kinematic-impact timing agreement without a common clock); and the Westney-comparisons study's cross-correlation sync, sliding-window coupling, and N-source envelope agreement (cross-view motion-envelope agreement, local motion-loudness coupling).

## API docs

[`_alignment` API reference](https://fourms.github.io/MGT-python/musicalgestures/_alignment/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_alignment.py)
