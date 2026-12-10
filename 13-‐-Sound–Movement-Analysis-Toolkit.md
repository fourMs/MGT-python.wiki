Many recordings are not videos. A motion-capture system gives positions, an
accelerometer gives motion, a force plate gives sway, and all of them are columns of
numbers over time. The functions here work directly on such numbers. They compute the
quantity of motion, audio features and the sway of a standing body, so the same
analysis serves whatever measurement device produced the data.

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes) for quantity of motion, [10 Pose and Motion Capture](10-‐-Pose-and-Motion-Capture) for landmark trajectories, and NumPy arrays ([NumPy for absolute beginners](https://numpy.org/doc/stable/user/absolute_beginners.html)).

No `MgVideo` or `MgAudio` object is required, only numpy arrays: position, pose and
accelerometer trajectories, waveforms, sway paths, physiological waveforms. Reading motion-capture files into such arrays is covered on
[Pose and Motion Capture](10-‐-Pose-and-Motion-Capture#mocap-io-micromotionmocap-re-exported-as-musicalgestures_mocap).

Quantity of motion and posturography live in [micromotion](https://github.com/fourMs/micromotion)
and are re-exported here, so `import musicalgestures as mg` reaches them; new code should import
from `micromotion` directly. Their signatures, defaults and return values are documented once, at <https://fourms.github.io/micromotion/>.

## Quantity of motion (`micromotion.qom`, re-exported as `musicalgestures._qom`)

The quantity-of-motion (QoM) functions work on position, pose-landmark and accelerometer data. The default band is `micromotion.BAND` (0.2–5 Hz). The video-based quantity of motion of the EyesWeb library is described in Camurri et al. (2004); micromotion measured with motion capture in people standing still is studied in Jensenius et al. (2014), Jensenius et al. (2017) and González Sánchez et al. (2018).

- `band_limited_qom()`: band-limited QoM from a position trajectory, computed as a band-pass filter followed by per-frame speed. Switches to a decimate-and-SOS regime for very low bands, such as 0.1–0.5 Hz postural sway, where a direct high-order band-pass is fragile. Returns `(speed, fs_out)`.
- `accel_to_speed()`: integrated speed from a 3-axis accelerometer. The signal is high-passed, integrated and high-passed again to remove drift.
- `group_qom()`: mean band-limited QoM and mean speed envelope over a group of markers or landmarks, for example head, shoulders, arms. Returns `(qom, speed, fs_out)`.
- `pose_qom()`: `group_qom()` tuned for 2-D MediaPipe pose landmarks in px/s, with a band that avoids landmark jitter. For extracting the landmarks themselves see [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture).
- `body_scale()`: median torso length, the shoulder-to-hip midpoint distance, as a body-size scale for framing-invariant comparisons.
- `normalized_qom()`: pose QoM divided by `body_scale()`, in body-lengths per second, so it is invariant to camera framing and zoom.
- `grid_qom()`: spatial-grid QoM from a stack of greyscale frames, as the thresholded inter-frame difference averaged per grid cell. Returns per-cell time series plus a mean-motion heatmap, for audience-region motion mapping.
- `envelope()`: Savitzky-Golay-smoothed, optionally z-scored envelope, for comparing motion and audio envelopes on a common scale.
- `bin_series()`: mean of consecutive, non-overlapping bins, for example a per-second QoM envelope from a per-frame speed series.

![The dancer's right wrist as raw position and band-limited speed, group speed envelopes for head, arms and legs, pose and normalised speed, and the smoothed and per-second envelopes](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_qom_functions.png)

*The quantity-of-motion functions on MediaPipe landmarks of the bundled dancer.avi, from a single wrist to a per-second envelope.*

![grid_qom on dancer.avi: per-cell quantity of motion on a 6×4 grid, overlaid on the video as a heatmap that follows the dancer's motion](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/grid_qom.gif)

### The trap: averaging the raw acceleration magnitude

Without the high-pass inside `accel_to_speed()`, the average of an accelerometer signal measures a different quantity.

A stationary accelerometer reads 1 g, because gravity is an acceleration and the sensor cannot tell it from any other. The time-average of the raw vector norm is therefore 1 g plus a small motion term, and between people it varies mostly by how each device happens to be calibrated. Nor does it measure tilt. The norm of a vector does not change when the vector is rotated, so a sensor tilted by any angle still reads exactly 1 g while it is still.

A standstill competition with 56 entrants, ranked on the mean of the raw norm from head-worn accelerometers, shows the cost:

- Of the 56, 11 scored below 1 g, the lowest by 9.3%. A correctly calibrated sensor held still cannot do that, since gravity is a floor and motion can only add to it. The whole field spanned 0.907 to 1.139 g, a range of 25% of its own smallest value.
- Against band-limited quantity of motion from the same recordings, the score correlated at rho = 0.16, p = 0.25. Real motion over the same field spanned a factor of 7.8, from 6.07 to 47.46 mm/s, so there was plenty to correlate with.
- Grouped by which of the eight sensor units a competitor wore, the score separated the groups at H = 48.1, p = 3.4e-08. Band-limited motion did not, H = 6.8, p = 0.45. The ranking therefore reflected the measurement devices more than the participants.
- Rescoring on motion moves 40 of the 56 by more than 10 places, the largest by 53, and shares nobody with the original podium.

Any of `accel_to_speed()`, `band_limited_qom()`, subtracting the mean, or working in the velocity domain avoids this, and none of them is more work than taking an average. Where the units of a file are unknown, `micromotion.identify_acceleration_unit()` reads them off the same gravity constant.

![Synthetic devices recording the same still body: the mean raw norm differs between devices and falls below 1 g for some, while the mean speed from accel_to_speed is the same](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_accel_trap.png)

*A synthetic demonstration, with one identical micromotion and a different constant offset on each device.*

Two checks apply beyond accelerometers. A sensor's constant offset survives every average, so check that a score's range is physically possible before asking whether it is interesting. A measure that separates devices better than it separates people is a measure of the devices. Riaz et al. (2023) compare inertial sensors on the same micromotion.

### Quick example

```python
import musicalgestures as mg

# Body-scale-normalised pose QoM from MediaPipe landmarks (N, 33, 2), fps=30
qom, speed, fs_out = mg.normalized_qom(landmarks, fs=30.0)

# Band-limited QoM from a single marker's mocap trajectory (N, 3), 100 Hz
sway_speed, fs_out = mg.band_limited_qom(marker_xyz, fs=100.0, lo=0.1, hi=0.5)

# Per-second envelope for comparison across data types
env = mg.bin_series(sway_speed, fs_out, bin_s=1.0)
```

## Motiongram data (`_motionanalysis`)

`motiongram_data(frames, orientation='y', frame_diff=True, normalize=True)` computes a motiongram as a plain numpy array from a stack of greyscale frames, and is implemented in MGT itself. `orientation='y'` collapses each frame to its per-row mean, giving image row against time (the y-motiongram), which suits an up-and-down path such as a mallet's approach and rebound. `orientation='x'` collapses each frame to its per-column mean, giving image column against time (the x-motiongram) for side-to-side motion. Both return time along the second axis. The values `'vertical'` and `'horizontal'` are deprecated aliases of `'y'` and `'x'`, removed in 2.0; [Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names) on the documentation site compares the two motiongrams. It is the numpy-level counterpart of the rendered motiongrams on [Video-based Processes](04-‐-Video‐based-Processes). Use it to get the motiongram as an array for further analysis, for example to feed `grid_qom()` or a peak-picker.

![motiongram_data of dancer.avi building up over time, first with orientation='x' (image column against time), then orientation='y' (image row against time)](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motiongram_orientation.gif)

## Audio feature extraction (`_audiofeatures`)

The audio features for sound–movement analysis use only SciPy and are implemented in MGT itself. They are plain functions on a mono waveform (`y`, `sr`) with no dependency on librosa. They complement the librosa-based, figure-producing `MgAudio` methods on the [Audio Analysis](09-‐-Audio‐based-Processes) page with lightweight numeric outputs. All onset detectors use the canonical peak-picker `pick_peaks()`, described on [Pulse, Cycles and Alignment](11-‐-Pulse,-Cycles-and-Alignment).

### Available functions

- `rms_envelope(y, sr, window=0.02)`: RMS energy envelope over consecutive, non-overlapping windows. Returns `(env, rate)`.
- `spectral_flux(y, sr, nperseg=2048, noverlap=1536)`: spectral-flux onset-detection function, the positive first difference of STFT magnitude summed over frequency. Returns `(flux, times)`.
- `spectral_flux_onsets(y, sr, nperseg=2048, noverlap=1536, threshold=None, min_interval=0.05)`: peak-picked onset times from `spectral_flux()`. The threshold defaults to the mean + 1 SD of the flux.
- `energy_onsets(y, sr, window=0.02, rel_threshold=0.15, min_interval=0.06)`: onset times from the RMS envelope's half-wave-rectified first difference. It is reliable for discrete strokes but over-fragments sustained rolls and tremolo.
- `t60_backward_decay(y, sr, window=0.02, spans=((-5, -35), (-5, -25)), rerise_db=6.0)`: T60-style reverberation time by an ISO-3382-inspired level-span regression on the RMS envelope, with no Schroeder backward integration. Returns `(t60, span)`.
- `attack_spectral_centroid(y, sr, attack=0.12, nperseg=2048, hop=512, window=0.02)`: energy-weighted mean spectral centroid over the first `attack` seconds after the RMS-envelope peak, which discriminates strike placement and damping.

The numeric defaults of `rms_envelope()`, `energy_onsets()`, `t60_backward_decay()` and `attack_spectral_centroid()` are provisional, to be tuned per dataset.

### Quick example

```python
import musicalgestures as mg
import soundfile as sf

y, sr = sf.read('/path/to/strike.wav')

onsets = mg.energy_onsets(y, sr, rel_threshold=0.15, min_interval=0.06)
t60, span = mg.t60_backward_decay(y, sr)
centroid = mg.attack_spectral_centroid(y, sr)
```

![A stretch of the pianist's waveform with the RMS envelope and energy onsets, and the spectral flux with its onsets](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_audio_onsets.png)

*energy_onsets and spectral_flux_onsets on a stretch of the bundled pianist.avi. The two detectors place most onsets together and differ on the repeated notes.*

![Two synthetic strikes with the same decay but different brightness, with the reverberation time and attack centroid returned for each](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_strike_features.png)

*t60_backward_decay and attack_spectral_centroid on two synthetic strikes with a known decay time.*

## Posturography and physiology (`micromotion.balance` / `micromotion.physio`)

These functions compute posturography (sway) and physiology features on plain arrays, such as a centre-of-pressure or marker path or a respiration waveform. They have no loaders or axis conventions of their own and are re-exported from micromotion as `musicalgestures._posture` and `musicalgestures._physio`.

### Posturography (`micromotion.balance`)

Three families of measures on a 2-D sway path, or a 1-D projection of one. The SDA, DFA and sample-entropy implementations are checked against synthetic signals with known answers in the test suite.

- Sway amount and geometry: `cop_sway_metrics()` computes path length and rate, 95% confidence-ellipse area, ML/AP ranges, SDs and their ratios, and mean sway frequency per axis, the time-domain measures defined in Prieto et al. (1996). `confidence_ellipse_area()` and `convex_hull_area()` give standalone area measures.
- Control dynamics and complexity: `stabilogram_diffusion()` is the Collins–De Luca SDA (Collins & De Luca, 1993), returning short- and long-term Hurst exponents plus a crossover time. `dfa()` is the detrended-fluctuation-analysis exponent (Peng et al., 1994; applied to head sway in standstill by González Sánchez et al., 2020), `sample_entropy()` (Richman & Moorman, 2000) measures regularity and predictability, `spectral_edges()` gives the median and 95% spectral-edge frequency, `sway_texture()` gives frozen fraction and burst rate, and `principal_axis_projection()` is the 1-D PCA reduction that feeds the rest.
- Direction and extent: `sway_orientation()` gives the principal sway-axis angle and anisotropy, `axial_rayleigh()` is a Rayleigh test for a shared preferred sway axis across sessions, and `spatial_extent()` gives dispersion radius, confidence-ellipsoid volume and drift ratio.

![cop_sway_metrics on a synthetic centre-of-pressure path: the sway trajectory draws itself, then the 95% confidence ellipse, principal sway axis and summary metrics appear](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/posturography.gif)

![A synthetic sway path with its principal axis, the mean square displacement curve with its two exponents, and the sway spectrum with its spectral edges](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_sway_measures.png)

*sway_orientation, stabilogram_diffusion, spectral_edges, dfa and sample_entropy on a synthetic centre-of-pressure path.*

### Physiology (`micromotion.physio`)

- `respiration_rate()`: windowed breathing rate in breaths per minute, via band-pass plus a per-window Welch spectral peak. Returns `{"rate_bpm", "times_s", "median_bpm"}`.
- `spectral_band_fractions()`: fraction of a signal's Welch power in each caller-supplied named band, relative to a total band. This is the generic cardiorespiratory QoM-artefact diagnostic, with no built-in dependence on a particular sensor.

![A synthetic breathing waveform, the breathing rate estimated in windows against the rate put in, and the power fractions of a chest-motion signal in the respiration and cardiac bands](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_respiration.png)

*respiration_rate and spectral_band_fractions on synthetic signals with a known breathing rate.*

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

## See also

- [Sound–Movement Analysis Toolkit](https://fourms.github.io/MGT-python/user-guide/sound-movement-toolkit/) on the documentation site: the task-reference summary of these functions
- [micromotion documentation](https://fourms.github.io/micromotion/) · [wiki](https://github.com/fourMs/micromotion/wiki): the reference for the QoM, posturography and physiology functions
- [`_audiofeatures`](https://fourms.github.io/MGT-python/musicalgestures/_audiofeatures/) and [`_motionanalysis`](https://fourms.github.io/MGT-python/musicalgestures/_motionanalysis/) API reference

## References

- Camurri, A., Mazzarino, B., & Volpe, G. (2004). Analysis of Expressive Gesture: The EyesWeb Expressive Gesture Processing Library. In *Gesture-based Communication in Human-Computer Interaction, LNAI 2915* (pp. 460–467). Berlin Heidelberg: Springer-Verlag. http://link.springer.com/chapter/10.1007/978-3-540-24598-8_42
- Collins, J. J., & De Luca, C. J. (1993). Open-loop and closed-loop control of posture: A random-walk analysis of center-of-pressure trajectories. *Experimental Brain Research*, 95(2), 308–318. https://doi.org/10.1007/BF00229788
- González Sánchez, V. E., Żelechowska, A., & Jensenius, A. R. (2018). Correspondences Between Music and Involuntary Human Micromotion During Standstill. *Frontiers in Psychology*, 9, 1382. https://doi.org/10.3389/fpsyg.2018.01382
- González Sánchez, V. E., Żelechowska, A., & Jensenius, A. R. (2020). Analysis of the Movement-Inducing Effects of Music through the Fractality of Head Sway during Standstill. *Journal of Motor Behavior*, 52(6), 734–749. https://doi.org/10.1080/00222895.2019.1689909
- Jensenius, A. R., Bjerkestrand, K. A. V., & Johnson, V. (2014). How still is still? Exploring human standstill for artistic applications. *International Journal of Arts and Technology*, 7(2/3), 207–222. https://doi.org/10.1504/IJART.2014.060943
- Jensenius, A. R., Żelechowska, A., & González Sánchez, V. E. (2017). The Musical Influence on People's Micromotion when Standing Still in Groups. *Proceedings of the Sound and Music Computing Conference*, 195–200. http://urn.nb.no/URN:NBN:no-58796
- Peng, C.-K., Buldyrev, S. V., Havlin, S., Simons, M., Stanley, H. E., & Goldberger, A. L. (1994). Mosaic organization of DNA nucleotides. *Physical Review E*, 49(2), 1685–1689. https://doi.org/10.1103/PhysRevE.49.1685
- Prieto, T. E., Myklebust, J. B., Hoffmann, R. G., Lovett, E. G., & Myklebust, B. M. (1996). Measures of postural steadiness: differences between healthy young and elderly adults. *IEEE Transactions on Biomedical Engineering*, 43(9), 956–966. https://doi.org/10.1109/10.532130
- Riaz, M., Upham, F., Burnim, K., Bishop, L., & Jensenius, A. R. (2023). Comparing inertial motion sensors for capturing human micromotion. *Proceedings of the sound and music computing conference 2023*. https://doi.org/10.5281/zenodo.8316051
- Richman, J. S., & Moorman, J. R. (2000). Physiological time-series analysis using approximate entropy and sample entropy. *American Journal of Physiology-Heart and Circulatory Physiology*, 278(6), H2039–H2049. https://doi.org/10.1152/ajpheart.2000.278.6.H2039
