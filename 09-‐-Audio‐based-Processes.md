Sound can be looked at too. A waveform shows how loud the recording is from moment to
moment, which for a dance session mostly means footsteps, breath, music and talk. A
spectrogram adds what the sound is made of—low rumble at the bottom, hiss and
consonants at the top—so a drum hit and a spoken word, equally loud, look nothing
alike. These methods draw sound so that it can be shown next to the motion.

Prerequisites: [02 Loading and showing videos](02-‐-Loading-and-showing-videos) and [06 Figures, Images, Lists](06-‐-Figures,-Images,-Lists).

Audio analysis methods work on both `mv.audio` (from an `MgVideo`) and `MgAudio` (for audio-only files), and compute their features with librosa (McFee et al., 2015). All methods return an `MgFigure`, save a PNG alongside the source file, and accept a `title` argument for the figure heading.

```python
import musicalgestures as mg

# From a video file
mv = mg.MgVideo('/path/to/video.avi')
audio = mv.audio

# Or load an audio file directly
audio = mg.MgAudio('/path/to/audio.mp3')
```

## Waveform

A waveform plots audio amplitude over time. It gives a quick overview of loudness and silence, and it is usually the first plot to make of a recording.

```python
waveform = audio.waveform()
waveform.show()
```

![Waveform of dance audio](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/waveform.png)
*Waveform: audio amplitude over time, giving a quick overview of loudness and silence.*

Pass `raw=True` to skip librosa post-processing and plot the raw sample values:

```python
waveform = audio.waveform(raw=True)
```

Set `colored=True` to render a frequency-coloured waveform, in the style of freesound.org. This draws the amplitude envelope with colour representing the spectral centroid, so bright and dull passages separate at a glance:

```python
colored = audio.waveform(colored=True)
colored = audio.waveform(colored=True, cmap='jet')
```

Any Matplotlib colormap name is accepted for `cmap`.

## Spectrogram

A mel spectrogram plots frequency content over time and is more informative than a waveform for most audio. Two sounds of equal loudness that look identical in the waveform look nothing alike here.

```python
spectrogram = audio.spectrogram()
spectrogram.show()
spectrogram = audio.spectrogram(raw=True)
```

![Mel spectrogram of dance audio](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/spectrogram.png)
*Mel spectrogram: frequency content over time, more informative than a waveform for most audio.*

## MFCC

Mel-frequency cepstral coefficients compactly describe the spectral envelope (the measured counterpart of timbre) over time and are widely used as audio features.

```python
mfcc = audio.mfcc()
mfcc = audio.mfcc(n_mfcc=20)
mfcc.show()

coeffs = audio.mfcc(autoshow=False).data['mfcc']   # numpy array (n_mfcc, frames)
```

![MFCC of dance audio](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/mfcc.png)
*MFCC: mel-frequency cepstral coefficients describing the spectral envelope, the measured counterpart of timbre, over time.*

## Chromagram

A chromagram maps audio energy onto the 12 pitch classes (C, C#, D, …, B) over time. It is useful for analysing harmony, chord progressions, and key.

```python
chroma = audio.chromagram()
chroma.show()
```

![Chromagram of dance audio](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/chromagram.png)
*Chromagram: audio energy mapped onto the 12 pitch classes over time, useful for harmony, chord progressions, and key.*

Three algorithms are available via `chroma_type`:

| `chroma_type` | Algorithm | Best for |
|---|---|---|
| `'cqt'` (default) | Constant-Q Transform (Brown, 1991) | Music with low-frequency content |
| `'stft'` | Short-Time Fourier Transform | Fast computation |
| `'cens'` | Chroma Energy Normalised Statistics | Robustness to timbre and dynamics |

```python
chroma_cqt  = audio.chromagram(chroma_type='cqt')
chroma_stft = audio.chromagram(chroma_type='stft')
chroma_cens = audio.chromagram(chroma_type='cens')
```

The `norm` and `cmap` arguments set the normalisation and colormap:

```python
chroma = audio.chromagram(norm=2, cmap='viridis')   # L2 norm, viridis colormap
chroma = audio.chromagram(norm=None)                 # no normalisation
```

The `chroma` array (shape `12 × frames`) is available in the returned `MgFigure`:

```python
mgf = audio.chromagram()
chroma_data = mgf.data['chroma']   # numpy array, shape (12, n_frames)
```

## Harmonic Percussive Source Separation (HPSS)

HPSS uses median filtering (Fitzgerald, 2010) to separate the harmonic and percussive components of the audio. Separating a drum track from sustained tones makes both easier to read. An optional residual component captures sounds between the two.

```python
hpss_fig = audio.hpss()
hpss_fig = audio.hpss(residual=True)
hpss_fig.show()
```

![Harmonic and percussive parts of the pianist's audio, as two mel spectrograms](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/audio_hpss.png)

## Tempogram

A tempogram estimates tempo by analysing onset strength over time using FFT, giving a view of rhythmic periodicity (Müller, 2015). Where a spectrogram shows what the sound is made of, a tempogram shows when things happen and how regularly.

```python
tempogram = audio.tempogram()
tempogram.show()
```

![Tempogram of dance audio](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/tempogram.png)
*Tempogram: rhythmic periodicity from onset strength over time, with an onset-strength panel above and the estimated tempo in the title.*

By default the figure includes an onset-strength panel above the tempogram. Pass `onset_strength=False` to draw the tempogram alone in a single panel (the same size as the spectrogram/chromagram):

```python
audio.tempogram(onset_strength=False).show()
```

The tempogram is drawn with a colourbar (matching the chromagram), and the estimated tempo is shown rounded to one decimal in the plot title, e.g. `Tempogram (estimated tempo = 112.3 BPM)`.

## Tempo and beat tracking

`tempo()` estimates the tempo and beat positions and renders the waveform with beat markers. Numeric results are in the returned figure's `.data`:

```python
t = audio.tempo()
t.show()

print(t.data['tempo'])            # BPM
print(t.data['beat_times'])       # beat positions (s)
print(t.data['beat_regularity'])  # 1.0 = perfectly even beats
```

![Tempo and beat tracking of dance audio](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/tempo.png)
*Tempo: the waveform with detected beat markers; numeric tempo, beat times, and regularity are in the figure's `.data`.*

Available `.data` keys: `tempo`, `beat_times`, `ibi` (inter-beat intervals), `beat_regularity`, `beat_phases`, `deviations_s`, `R_beat`, `mu_beat`, `T_fit`, `t0_fit`, `p_rayleigh`.

## Beat statistics

`beat_statistics()` measures each detected beat against a local grid, predicted by a straight line through the four beats on either side of it, and shows the result as a polar phase histogram and a time series of deviations in milliseconds. A slow change of tempo therefore does not count as timing deviation: what remains is whether single beats come early or late against where their neighbours lead one to expect them. It requires at least four detected beats.

```python
stats = audio.beat_statistics()
stats.show()
```

The polar plot shows the mean resultant vector length `R` (concentration of timing) and a Rayleigh-test p-value (`p` small = significantly consistent timing).

On an `MgVideo`, `beat_statistics()` defaults to `source='motion'` and runs the timing analysis on onsets detected in the quantity of motion. `video.audio.beat_statistics()` always analyses the audio track. Pass `source='audio'` to analyse the audio track of the video:

```python
mv = mg.MgVideo('dance.mp4')
mv.beat_statistics()                   # default — onsets in the quantity of motion
mv.beat_statistics(source='motion')   # explicit; same as the default
mv.beat_statistics(source='audio')    # the audio track instead
mv.audio.beat_statistics()            # the audio track (always audio)
```

`source='motion'` returns an `MgFigure` whose `.data` holds the motion tempo, beat times, regularity, and phase deviations, the same fields as the audio version.

![Beat statistics of the pianist example: beat phase and each beat's deviation from a local grid](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/audio_beat_statistics.png)

## Self-Similarity Matrix (SSM)

Audio SSMs compare feature frames against each other to reveal repeating structure (verse/chorus, loops, etc.; Foote & Cooper, 2003). Supported features are `'spectrogram'`, `'chromagram'`, and `'tempogram'`.

```python
spectrossm = audio.ssm(features='spectrogram')
chromassm  = audio.ssm(features='chromagram', cmap='magma', norm=2)
spectrossm.show()
```

SSMs can also be computed on visual features from `MgVideo`; see [Video‐based Processes](04-‐-Video‐based-Processes).

![Tempogram of the pianist's audio and its self-similarity matrix, in which the passages near 10 s and 27 s resemble each other](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/audio_ssm.png)

## Audio descriptors

`descriptors()` plots five spectral features over time in a single figure:

- RMS energy (the measured correlate of loudness)
- Spectral flatness (noisiness vs. tonality)
- Spectral centroid (brightness)
- Spectral bandwidth (frequency spread)
- Spectral rolloff (at 1% and 99% of total energy)

```python
descriptors = audio.descriptors()
descriptors.show()
```

![Audio descriptors of dance audio](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/descriptors.png)
*Audio descriptors: RMS energy, spectral flatness, centroid, bandwidth, and rolloff plotted over time in a single figure.*

Set `save_data=True` to also write the per-frame descriptor time series to disk (csv/tsv/txt), mirroring `motiondata`:

```python
audio.descriptors(save_data=True, data_format='csv')   # or 'tsv' / 'txt' / ['csv','txt']
# writes <name>_descriptors.csv with columns:
# Time, RMS, Centroid, Bandwidth, Rolloff, RolloffMin, Flatness
```

Descriptors can be overlaid on motion plots by passing `audio_descriptors=True` to `motionplots()`:

```python
mv.motionplots(audio_descriptors=True)
```

## Sound and motion together

When the sound and the motion come from the same performer (e.g. a dancer who is also the sound source), several `MgVideo` methods compare them directly: `tempo_similarity()`, `phase_synchrony()`, `structure_comparison()`, `motion_audio_coupling()`, and `dynamics_coupling()`. They are methods of `MgVideo` because they need both tracks. [Video-based Processes](04-‐-Video‐based-Processes#sound-and-motion-together) shows the calls, and [Audio–Video Analysis](https://fourms.github.io/MGT-python/user-guide/audio-video/) on the documentation site explains each one with a figure. The pictures below show what each returns.

![Audio–motion tempo similarity of the pianist: the audio onset strength and the quantity of motion over time, and their cross-correlation by lag](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/tempo_similarity.png)

*`tempo_similarity()`: the two envelopes with their tempi, and the cross-correlation that gives the lag of best agreement.*

![Phase synchrony of the dancer: the band-passed audio and motion signals, and a polar histogram of their phase difference](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/phase_synchrony.png)

*`phase_synchrony()`: the two band-passed signals, and how their phase difference is distributed.*

![Structure comparison of the dancer: the self-similarity matrix of the audio, that of the motion, and the absolute difference between them](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/structure_comparison.png)

*`structure_comparison()`: the audio and the motion each as a self-similarity matrix, and where the two differ.*

![Per-body-part coupling of the dancer to the music: a body map coloured by correlation, and the markers ranked by it](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/body_audio_coupling.png)

*`motion_audio_coupling()`: how strongly each body marker's speed follows the audio onsets.*

![Audio loudness against quantity of motion for the dancer: both over time, and as a scatter plot](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dynamics_coupling.png)

*`dynamics_coupling()`: loudness and quantity of motion over time, and plotted against each other.*

`MgVideo.sonomotiongram()` turns a motiongram back into sound and returns an `MgAudio`: the y-motiongram by default (`sonogram='vertical'`), the x-motiongram with `sonogram='horizontal'` ([Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names)).

![The dancer's y-motiongram above the spectrogram of its sonomotiongram, where the vertical position of motion becomes frequency](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_sonomotiongram.png)

*The motiongram and the spectrogram of the sound made from it, on the same time axis.*

## See also

- [Audio Analysis](https://fourms.github.io/MGT-python/user-guide/audio-analysis/) on the documentation site: the reference for this chapter

## References

- Brown, J. C. (1991). Calculation of a constant Q spectral transform. *The Journal of the Acoustical Society of America*, 89(1), 425–434. https://doi.org/10.1121/1.400476
- Fitzgerald, D. (2010). Harmonic/Percussive Separation Using Median Filtering. *Proceedings of the International Conference on Digital Audio Effects*, 7.
- Foote, J. T., & Cooper, M. L. (2003). Media segmentation using self-similarity decomposition. *Proceedings of SPIE*, 5021, 167–175. http://www.fxpal.com/publications/FXPAL-PR-03-186.pdf
- McFee, B., Raffel, C., Liang, D., Ellis, D., McVicar, M., Battenberg, E., & Nieto, O. (2015). librosa: Audio and Music Signal Analysis in Python. *Proceedings of the International Python in Science Conference*, 18–24. https://doi.org/10.25080/Majora-7b98e3ed-003
- Müller, M. (2015). *Fundamentals of Music Processing*. Springer International Publishing. https://doi.org/10.1007/978-3-319-21945-5
