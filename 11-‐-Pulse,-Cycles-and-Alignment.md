Clapping, drumming and stepping all produce a series of moments in time, and rhythm
lies in the intervals between them. MGT finds the pulse in a video's motion, groups
strokes into cycles, and measures whether one stream leads or lags another, motion against
sound or one performer against the other.

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes) for quantity of motion, [09 Audio-based Processes](09-‐-Audio‐based-Processes) for onsets and tempo, and NumPy arrays ([NumPy for absolute beginners](https://numpy.org/doc/stable/user/absolute_beginners.html)).

Motion tempo and levels work on an `MgVideo`. The peak, cycle and alignment functions are numpy/scipy functions for any
1-D signal or list of event times (onset-detection functions, quantity-of-motion curves,
accelerometer speed, audio envelopes), with no `MgVideo` or `MgAudio` object required.

## Pulse in a video: motion tempo and levels

`motiontempo()` gives one tempo for the motion in a video, and `motion_levels()` every
periodicity in it. Both first remove a rhythm that the video file itself adds.

### The encoder's rhythm

Frame differences of a compressed video carry a rhythm that is not motion. An encoder places a keyframe at a fixed interval, often every 12 frames, and the frame difference jumps there. A frame-rate conversion repeats a frame at a fixed interval, and the difference to a repeated frame is nearly zero. Both are periodic and lie where human tempo is looked for. In the raw quantity of motion of the bundled `dancer.avi`, the strongest component is at 125 per minute, which is its keyframe every 12 frames at 25 frames a second. In that of `pianist.avi` it is at 300 per minute, a near-repeated frame every sixth.

`motiontempo()` therefore removes what repeats on an exact frame lattice before it estimates. It then estimates the tempo in windows of 12 s, because played and danced tempo moves by phrase and one spectrum over a whole recording smears a moving tempo. It reports a tempo when half of the windows agree with their median to within 8%. The threshold is half because a tempo that fluctuates with its phrases often has a third of its windows off the median, while a recording without a tempo stays below. For a recording of a minute or two, raise `min_share` when a false tempo costs more than a missed one:

```python
import musicalgestures as mg
mv = mg.MgVideo(mg.examples.pianist)
mt = mv.motiontempo()
mt.data['tempo_bpm']         # the median over the windows; NaN when there is no tempo
mt.data['tempo_quartiles']   # its spread
mt.data['tempo_curve']       # the tempo per window, at mt.data['tempo_times']
mt.data['tempo_share']       # the share of windows that agree
mt.data['frame_locked']      # the lattices that were removed
mt.data['reason']            # why there is no tempo, or None
mv.motiontempo(clean=False)  # the frame differences as they are
```

![Motion tempo of the bundled pianist example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motiontempo.png)

*`motiontempo()` on the bundled `pianist.avi`: the tempo holds near 110 per minute and moves a little with the phrases.*

The pianist comes out at 109 per minute with quartiles 105 to 112 (68% of its 22 windows agree), beside 112 for its sound. The dancer moves fluently to sound without a pulse and correctly comes out with no tempo (31% of its 13 windows agree). Windows of smooth unpulsed motion meet the rule in about one recording of a minute in ten, one of two minutes in forty, and none of 400 recordings of five minutes. Both example files also carry a second, weaker lattice, of 25 and of 33 frames. The cleaning leaves motion itself alone. Motion does not keep an exact whole number of frames for a whole recording, and when it does, its harmonics fade, because a body needs several frames to move. `tempo_similarity()` uses the same estimate, and `folded()`, `beat_statistics(source='motion')`, `phase_synchrony()` and `dynamics_coupling()` read the same cleaned signal. Cleaning is an analysis step, and the quantity of motion that `motion()` writes to its data file is left as measured.

### Several levels at once

Music runs at several temporal levels at the same time, and body motion to music can lock to more than one of them (Burger et al., 2018). The hands subdivide the beat, beats group into bars and bars into phrases, and a passage may come round again after half a minute. `motiontempo()` reports one of these levels, the one strongest in most windows of the beat range. `motion_levels()` lists all of them, from tens of seconds down to eight per second, and promotes none to the tempo:

```python
levels = mv.motion_levels()          # compared with the recording's sound by default
for level in levels['levels']:
    print(level['rate'], level['period'], level['presence'], level['significant'],
          level['frame_locked'], level['supported'], level['family'], level['ratio'])
mv.motion_tempogram().show()         # the picture, with the sound's beneath
```

Each level has its rate (per minute) and period, its strength against a stated null, its presence (the share of windows in which it stands out), a flag when it falls on the encoder's frame lattice or one of its harmonics, and whether the recording's sound has it too. Levels at 3/2, 2, 3 and 4 times each other form one metrical family. From 20 per minute up the signal is read in the windows `motiontempo()` uses, and the null is signals with the same broad spectrum and random phases. Below that, a level is a peak of the autocorrelation, as for `folded(search='slow')`.

![Motion tempogram of the bundled pianist example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pianist_motion_tempogram.png)

*`motion_tempogram()` on the bundled `pianist.avi`: the motion above, the sound beneath, time along and rate up on a logarithmic axis. The beat near 113 per minute (111 in the sound) and levels at twice and three times it, one family.*

The pianist has a beat at 113 per minute, present in 55% of the windows (111 in the sound), and levels at twice (212) and three times (324) the beat from the faster motion of the hands. These faster levels are weaker in the motion than in the sound. They are present in 14% and 23% of the windows and below chance in the motion alone, but above chance in the sound (212 and 346), so they are listed as supported, and all three form one family. Nothing comes round a second time. The dancer has no level in the beat range. Its music comes three times, at 21.3 s, plain in its loudness (correlation 0.96 against a chance level of 0.41). The motion's strongest repetition lies at the same period, 21.4 s, but at 0.28, below the 0.42 that its own length and smoothness reach by chance. No level of either is on a frame lattice.

![Motion tempogram of the bundled dancer example: the motion above and the sound beneath, rate per minute against time](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motion_tempogram.png)

*`motion_tempogram()` on the bundled `dancer.avi`: no level in the beat range, and the long repetition that the motion and the sound share.*

A sharp burst of motion once per beat has components at two and three times the beat as well, so the faster members of a family are either a subdivision or the shape of the beat's gesture. Whether each level stands out window by window tells them apart where they come and go on their own. In the pianist, the levels at twice and three times the beat stand out together in the windows centred from 38 to 50 s, where the beat level does not, a passage of faster figures in the hands.

#### How the levels are found

From 20 per minute up (a period of 3 s or shorter) the signal is read in windows of 12 s, 4 s apart, as `motiontempo()` reads it, a Fourier tempogram (Müller, 2015). The spectrum of each window is taken relative to its own median within an octave to each side, which gives its prominence. A level is a peak of the prominence averaged over the windows. The null is a set of signals whose power spectrum is the signal's own, averaged over 24% to each side, with random amplitudes and phases. These signals keep the slope of the motion's spectrum and its broad bumps and lose its lines. A level's strength is its mean prominence over theirs at the same rate, and chance is the strength that 95% of them stay below at their strongest rate anywhere in the range, so that looking at every rate at once does not by itself produce levels. Presence is the share of windows in which the level stands above what 95% of null windows reach. It is near 1 for a steady level and near 0.05 for one that is not there. A level must beat chance and be present in at least 10% of the windows.

Below 20 per minute a window holds too few cycles, and a level is a peak of the autocorrelation of the signal smoothed to 0.5 Hz, since a steady beat correlates with itself at every multiple of its period and those multiples are the beat again. Its strength is the correlation, and chance is what 95% of signals with the same smoothness and random phases reach, and at least 0.25. A passage that comes three times rarely beats chance on its own, so a slow lag that coincides with a slow level of the sound is listed too, marked as not significant.

Both ranges are tested at 5%, so smooth unpulsed motion still shows a weak level now and then, and 5 of 40 such signals of 90 s had one. Read a level with a presence near 10%, or a slow one barely above chance, as a candidate. A level within 2.5 per minute of a frame lattice line is flagged. The lattice is removed, but motion at that rate cannot be told from what remains of it, so read such a level only when the sound has it as well.

Two numbers elsewhere are not levels. `beat_statistics(source='motion')` reports the rate of its motion onsets, 191.5 per minute on the pianist. This is a count of the peaks its detector accepts, and signals with the same spectrum and no order exceed it (211 to 234). `motiondescriptors()` reports the largest bin of the whole recording's spectrum, 21.0 per minute for the dancer and 13.5 for the pianist. Motion has more power the slower it is, and signals with the same broad spectrum and no order put theirs below 30 per minute nearly every time.

## Peak picking and cycle analysis (`_peaks` / `_pulse`)

`pick_peaks()` is the toolbox's one canonical peak-picker, shared by the pulse and audio-feature event detectors. Suitable parameter values differ by signal type, since hand-acceleration impacts, audio energy onsets and wrist-speed peaks need different thresholds and intervals. Tune them to the signal at hand. The docstring lists provisional values per signal type.

`_pulse` builds on `pick_peaks()` to segment a stream of stroke onsets into rhythmic cycles and fit an accelerando model. It suits any cyclic, accelerating onset sequence, such as a ritual drum pattern of double strokes that speeds up.

![Strokes, cycle intervals and a fitted accelerando](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pulse_accelerando.png)

### Available functions

- `pick_peaks(x, fs=1.0, smooth=3, rel_threshold=0.5, min_interval=0.3, rel_prominence=0.2, threshold=None, prominence=None)`: an adaptive peak-picker with optional moving-average smoothing, a relative/absolute amplitude threshold, a minimum inter-peak interval, and an optional prominence gate. Returns integer sample indices.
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

![pick_peaks marks the larger peaks of the dancer's quantity of motion, and motion_onsets marks the steepest rises](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_peaks_onsets.png)

*The two ways of finding events in a quantity-of-motion curve, on the dancer's smoothed motion.*

![Pulse segmentation: detected onsets are grouped into numbered stroke cycles, and fit_accelerando fits an exponential accelerando to the per-cycle IOIs](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pulse_segmentation.gif)

## Audio–motion alignment (`_alignment`)

These functions estimate lead/lag and align events between two independently-clocked streams (e.g. audio onsets vs. motion onsets, or two camera angles). They take numpy arrays of envelopes or event times.

### Available functions

- `xcorr_lag(x, y, fs, max_lag=1.5)`: canonical lead/lag estimate between two signals by cross-correlation, searched within ±`max_lag` seconds; returns `(lag, r)`, positive lag = `y` happens after `x`.
- `envelope_lag(x, y, rate, max_lag_s=1.5)`: thin wrapper around `xcorr_lag()` for envelope-to-envelope lags (e.g. voice vs. motion envelope).
- `per_cycle_motion_delta(cycle_starts, motion_times, lookback=0.3)`: for each rhythmic cycle (see [Peak picking and cycle analysis](#peak-picking-and-cycle-analysis-_peaks--_pulse) above), the time of its assigned motion onset minus the cycle start.
- `anchor_and_match(times_a, times_b, anchor_a=None, anchor_b=None, weights_a=None, weights_b=None, window=0.15)`: per-take relative event alignment between two streams with independent clocks. Both streams are anchored at their strongest event, then non-anchor events are matched one-to-one within ±`window` seconds. Returns signed offsets (`b` minus `a`).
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

![The dancer's audio onset strength and quantity of motion with their lag, the offsets between matched audio and motion onsets, the correlation in sliding windows, and the agreement between the motion of four image quadrants](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_alignment_measures.png)

*The alignment measures on the dancer: `xcorr_lag()` on the two envelopes, `anchor_and_match()` and `offset_stats()` on their onsets, `sliding_correlation()` over time, and `envelope_agreement()` on the quantity of motion in the four quadrants of the image.*

![xcorr_lag: the motion envelope slides against the audio envelope while the correlation-vs-lag curve fills in; the peak marks the lag that aligns the two](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/alignment_xcorr.gif)

## See also

- [Sound–Movement Analysis Toolkit](https://fourms.github.io/MGT-python/user-guide/sound-movement-toolkit/) on the documentation site: the task-reference summary of these functions
- [`_motiontempo`](https://fourms.github.io/MGT-python/musicalgestures/_motiontempo/) and [`_levels`](https://fourms.github.io/MGT-python/musicalgestures/_levels/): motion tempo and levels
- [`_peaks`](https://fourms.github.io/MGT-python/musicalgestures/_peaks/), [`_pulse`](https://fourms.github.io/MGT-python/musicalgestures/_pulse/) and [`_alignment`](https://fourms.github.io/MGT-python/musicalgestures/_alignment/) API reference

## References

- Burger, B., London, J., Thompson, M. R., & Toiviainen, P. (2018). Synchronization to metrical levels in music depends on low-frequency spectral components and tempo. *Psychological Research*, 82(6), 1195–1211. https://doi.org/10.1007/s00426-017-0894-2
- Müller, M. (2015). *Fundamentals of Music Processing*. Springer International Publishing. https://doi.org/10.1007/978-3-319-21945-5
