How can an hour of motion be studied without watching an hour of video? One way is to turn
the video into pictures that summarise it. A motion video keeps only what changed
between frames, so a still body disappears and a moving arm remains. A motiongram
compresses the whole recording into one image where time runs along one axis. A dancer
crossing the room draws a diagonal line, and a jump draws a spike. The sections below
describe what each picture can and cannot show.

Prerequisites: [02 Loading and showing videos](02-‐-Loading-and-showing-videos) and [03 Preprocessing](03-‐-Preprocessing). The terms (motion video, motiongram, videogram, quantity of motion) are defined on [Concepts](https://fourms.github.io/MGT-python/concepts/#terms), and the result objects the methods return (`MgImage`, `MgList`, `MgFigure`) are explained in [06 Figures, Images, Lists](06-‐-Figures,-Images,-Lists).

The methods are called on an `MgVideo` object and return a result that can be displayed or
chained into further methods. All methods, with what they return, are listed on [Video Analysis](https://fourms.github.io/MGT-python/user-guide/video-analysis/#choosing-a-method)
on the documentation site. Skeletons and pose plots are in [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture),
and motion tempo and its levels in [Pulse, Cycles and Alignment](11-‐-Pulse,-Cycles-and-Alignment#pulse-in-a-video-motion-tempo-and-levels).

## Quick example

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')

motion_video = mv.motion()
motion_video.show()
mv.show(key='horizontal')    # y-motiongram

motiongrams = mv.motiongrams()
motiongrams[0].show()   # x-motiongram
motiongrams[1].show()   # y-motiongram
motiongrams.show(key='vertical')   # select a panel by orientation
```

`motion()` renders the motion video and, on the way, the two motiongrams, a motion plot and per-frame data such as the quantity of motion (QoM), one number per frame saying how much changed. All three terms are defined on [Concepts](https://fourms.github.io/MGT-python/concepts/#terms).

## Motiongrams and videograms

The motiongram collapses each motion frame onto one axis and stacks the result over time (Jensenius, 2006). The y-motiongram collapses the frames onto the y-axis and flows left to right, so vertical motion draws waves. The x-motiongram collapses onto the x-axis and stacks top to bottom, so horizontal travel draws a diagonal.

![y-motiongram of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motiongram_h.png)

*y-motiongram: vertical motion collapsed onto the y-axis, flowing left to right over time.*

![x-motiongram of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motiongram_v.png)

*x-motiongram: horizontal motion collapsed onto the x-axis, stacked top to bottom over time.*

Videograms apply the same collapsing to the source frames directly, without first computing frame differences (Jensenius, 2013). They show the full scene content over time, not only the motion, so a still body remains as a steady band. Use motiongrams to study motion, and videograms to study what the camera saw.

```python
videograms = mv.videograms()    # returns MgList[MgImage, MgImage]
videograms.show(key='horizontal')
```

Two methods build on the motiongram. `sonomotiongram()` turns it back into sound (Jensenius & Godøy, 2013). The matrix is treated as a magnitude spectrogram—spatial position becomes frequency, motion intensity becomes amplitude—and resynthesised to audio with an inverse STFT (Griffin–Lim; Griffin & Lim, 1984). It returns an `MgAudio`, so the result can be played or analysed like any other audio. `ssm()` compares each column of a motiongram or videogram against all the others, so periodic motion appears as stripes parallel to the diagonal. `combine=True` folds both axes of motion into a single matrix.

## One image from a whole clip: density and recency

Three methods compress a whole recording into a single image. They look similar, but they differ in whether time order matters.

- `average()` is the pixel-wise mean of all frames, a long exposure of the whole scene. It is an alias for `blend(component_mode='average')`.
- `heatmap()` accumulates the absolute frame-to-frame difference into a colour-mapped image, so hot regions mark where the most change happened. By default the heat is overlaid on a dimmed average frame for spatial context.
- `motionhistory()` renders a Motion History Image (MHI; Bobick & Davis, 2001), where brightness encodes when motion last happened. Recent motion is bright and older motion fades.

| Visualisation | Each pixel encodes | Time order |
|---|---|---|
| `heatmap()` and `motion().average()` | how much motion happened there (density) | order-independent; reversing the frames gives the same image |
| `motionhistory()` | when motion last happened there (recency) | order-dependent; reversing the video inverts the image |

Consider a dancer crossing the frame from left to right. `heatmap()` draws a uniformly bright band along the whole path, which does not show the direction. `motionhistory()` draws a gradient along the path, dark where they were early and bright where they were recently, so the direction of travel can be read from the still image.

![Motion heatmap of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/heatmap.png)

*Heatmap: accumulated frame-to-frame difference, overlaid on the dimmed average frame.*

![Motion History Image of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motionhistory.png)

*Motion History Image: brightness encodes how recently motion happened at each pixel.*

`motionhistory()` decays old motion over a window so the image does not blow out. `decay` sets how long a mark persists as a fraction of the clip, `threshold` sets the motion sensitivity, and `blur` suppresses speckle. `normalize` defaults to `False` because the MHI is already built in the 0–1 range. When the final frames are static, normalising amplifies faint residual trails and over-brightens the image. `motion()` applies the given `threshold` and `filtertype` when defining motion, whereas `motionhistory()` uses its own internal frame-difference threshold, so what counts as motion can differ slightly between the two.

`history()` produces a video, not a single image, in which each frame carries a trail of the last `history_length` frames. Applied to a motion video, as in `mv.motionvideo().history()`, it emphasises the motion traces.

## Cleaner silhouettes

`silhouette_waterfall()` and `spacetime_volume()` extract silhouettes with MediaPipe selfie segmentation when it is available, and otherwise by background subtraction against the average frame, which works best for static-camera recordings. Control the extraction with `method='auto'`, `'mediapipe'` or `'bgsub'`. The two methods share the cleanup settings. Raise `threshold` to reject background noise, tune the morphological `kernel_size`, and set `keep_largest=True` to keep only the person's blob.

```python
mv.silhouette_waterfall(n_samples=40, threshold=0.15, keep_largest=True).show()
mv.silhouette_waterfall(axes=False).show()   # clean render, no axes or labels
```

![Silhouette waterfall of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/silhouette_waterfall.png)

*Silhouette waterfall: the silhouette profile cascading along a time axis in 3D.*

The space-time pictures complement each other. `spacetime_volume()` shows the body moving through space over time, the waterfall shows spatial occupancy flowing over time, and the MHI compresses the recency of motion into one frame. `multishot()` segments differently, with its own note on [The Effects of Filtering](05-‐-The-Effects-of-Filtering).

## Silhouette panels

`silhouette_panels()` shows one person at regular intervals as a row of panels, the layout of Eadweard Muybridge's plates of human and animal locomotion (Muybridge, 1955). Each panel is one instant, numbered and timed, with the person as a dark silhouette on a paper-coloured ground. All panels share one crop, so a step to the side shows as a change of place.

```python
mv.silhouette_panels(n_panels=12).show()                         # evenly spread over the recording
mv.silhouette_panels(start=65, step=0.5, n_panels=24, cols=12)   # two rows, half a second apart
mv.silhouette_panels(times=[3.0, 7.5, 12.0], landmarks=True)     # chosen instants, with a stick figure
```

![Silhouette panels of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_silhouette_panels.png)

*`silhouette_panels(n_panels=8)` on the bundled `dancer.avi`, with pose landmarks drawn on the silhouettes.*

With `held=True`, which is the default here, the silhouette includes what the person holds. A person segmentation ends at the body, so the instrument is found another way. Whatever differs from the empty room (`room_plate`) inside a box around the person, and touches the body or sits next to it, is added. `silhouette_waterfall()` and `spacetime_volume()` take the same option. The functions behind it take arrays and work with any segmenter. `held_silhouette(person, frame, plate)` returns the combined mask, `held_axis(person, frame, plate)` returns the object's long axis as `(x1, y1, x2, y2)` or `None`, and `held_axes(video)` gives that line for every frame.

The method assumes:

- A fixed camera and one person. Where several people are in shot, the largest is taken.
- An object that differs from the room behind it.
- An empty room plate. A performer who stands on one spot for most of the recording is partly in the plate. The silhouette then takes in a rim along the body, and `held_axis` can return a line for a person who holds nothing (about 15% of frames on the bundled dancer). Check a few frames before trusting the lines.

A panel in which no person is found stays empty and is counted. The returned image's `data` has `found` (one boolean per panel) and `n_empty`, and a warning states the number. When no panel holds a person, an error says so.

## Where, when, or both

A picture of motion answers one of three questions. Spatial: where in the frame was the motion? Temporal: when was there motion, and does it repeat? Spatial-temporal: where along one axis, at each moment? The heatmap and the motion history image are spatial, the motion plots are temporal, and motiongrams and videograms are spatial-temporal. Four more pictures cover the three questions. All four read the video in one pass with constant memory, so they work on recordings from a few seconds to an hour long:

```python
mv.time_composite()                        # spatial: where, coloured by when
mv.activity_raster()                       # temporal: body regions over time
mv.folded(period=21.3)                     # temporal: one period per row
mv.slitscan(axis='x', position='motion')   # spatial-temporal: one pixel column over time
```

### Spatial: `time_composite()`

Each moment of the recording has a hue, from early to late. A pixel that moved is painted in the hue of the moment it moved, over the dimmed average frame, and the stronger the motion, the brighter the colour. Where a pixel moved more than once, the strongest moment wins, so a performer who stays in one place does not end up painted in the colour of the last seconds. `combine='latest'` lets the last moment win, which suits somebody crossing the room once. `mask=` takes a `MaskTrack` or a silhouette function, so that only one person's motion is coloured.

![Time-coloured composite of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_time_composite.png)

*`time_composite()` on the bundled `dancer.avi`: the arm sweeps of the first 20 seconds in purple, those of the end in yellow.*

### Temporal: `activity_raster()`

The raster has one row per body region (head, torso, arms, hands, legs, from pose landmarks, the body points found by [pose estimation](10-‐-Pose-and-Motion-Capture)) or one row per person (pass a `MaskTrack` as `track`). Time runs along the horizontal axis, and colour shows how much that row moved. Rows are scaled to their own range by default, since hands move faster than a torso and a near person fills more pixels than a far one. `scale='shared'` compares amounts. A missing measurement is drawn in grey and not as zero. `activity_raster(values, times, labels)` draws any `(frames, rows)` array.

![Activity raster of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_activity_raster.png)

*`activity_raster()` on the bundled `dancer.avi`.*

### Temporal: `folded()`

The quantity of motion is cut at a period and stacked with one period per row, so that what repeats lines up vertically. A steady pulse is a straight vertical band, and a period that differs from the folding period is a slant. Give `period` in seconds, or leave it out to have it estimated. `search='tempo'` (the default) looks for a steady pulse, and `search='slow'` for a passage that comes round again. When there is no clear period, an error says so and asks for one.

![Folded view of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_folded.png)

*`folded(period=21.3)` on the bundled `dancer.avi`, a recording with no tempo and one slow repetition: the same music comes three times, and each row is one time through. The bright bands in the second half of each row are where the three line up.*

`search='slow'` looks for such a repetition, tens of seconds long, in the autocorrelation of the smoothed signal, and accepts it only when it is stronger than a signal of the same smoothness reaches by chance. Three cycles are little evidence. In the dancer video the sound repeats clearly and the motion follows weakly at the same period, so the period of the picture comes from the loudness of the sound. The pianist is the opposite case, a recording with several simultaneous levels and no repetition, and `motion_tempogram()` is the picture for it. Both videos are described on the [examples page](https://fourms.github.io/MGT-python/examples/#the-two-example-videos).

### Spatial-temporal: `slitscan()`

One pixel column (`axis='x'`) or row (`axis='y'`) of every frame is kept, in colour, and the lines are laid side by side, as in strip photography. A videogram averages across the frame, so everything leaves a blurred trace. The slit keeps one line sharp and shows only what crosses it. Put the line at a pixel, at the strongest motion (`position='motion'`), or on a tracked point with `follow=` (a `MaskTrack` or pose landmarks), so that it stays on the performer.

![Slit-scan of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_slitscan.png)

*`slitscan(axis='x', position='motion')` on the bundled `dancer.avi`: the frame's height against 63 seconds.*

## Many moments in one picture

`multishot()` is chronophotography: many moments of a recording laid into one picture. By
default the moments are chosen for spatial separation on a median `room_plate`, so that bodies
do not land on top of each other. `animate=True` writes a looping GIF of the build-up, one body
per frame in time order.

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_multishot.png" width="420" alt="Multishot chronophotograph of the bundled dancer example">

*`multishot(n_bodies=6)` on the bundled `dancer.avi`. For a dancer who stays on one spot, the selection spreads the gesture and not the position on the floor, giving a Marey-style chronophotograph (Braun, 1992) of the arms. A dancer who travels reads as separate figures across the room.*

With `select="even"`, `colorize=True` and `opacity=0.3`, twenty evenly spaced moments are
masked, tinted by time and laid at low opacity over the average image. Posture and the
angle of an instrument across a whole recording then become a fan of silhouettes. `contact_sheet()`
with a list of times and `columns=4` shows the same moments plainly. When the frame cuts the
performer (feet below it), `allow_edge=True` keeps them.

```python
import numpy as np
times = np.linspace(60, 900, 20)
fan, room = mg.multishot('take.mp4', n_bodies=20, n_candidates=20, select='even', colorize=True,
                         opacity=0.3, background='average', allow_edge=True)
mg.contact_sheet(['take.mp4'] * 20, at=list(times), columns=4,
                 labels=[f'{t:.0f} s' for t in times])
```

## The typical frame and the use of space

`typical_frame(video, start, end)` samples 200 frames evenly over a stretch and returns the
medoid. This is the real frame closest to the per-pixel median of the samples, which shows the
usual posture sharply where `average_image()` gives a blur. It also returns two occupancy maps.
`occupancy` is the share of samples in which the body covers a pixel, found with MediaPipe person
segmentation. With `segmenter="plate"` only what moves is found, since a performer who stays put is
in the median. `motion_occupancy` is the share of samples in which a pixel outside the body changes
over `motion_step` seconds. Its threshold is relative to the noise of the frame pair, so that slow
changes of daylight do not count. For a trombone player this map shows the slide's reach, which the
body mask leaves out, and it also catches anything else that moves.

`draw_typical(result)` draws the body as yellow contours (5%, 25% and 50% of the time), the
motion layer as cyan contours (5% and 20%), a white outline of everything reached and a small
key. `style="heat"` lays the maps over the frame as colour, which tints the person and
reads less clearly. The core of the drawing is the person, and the halo is their reach.

```python
import musicalgestures as mg
r = mg.typical_frame("performance.mp4", 60, 900, width=640, n_frames=200, hwaccel="cuda")
img = mg.draw_typical(r)            # RGB
```

![Average image of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/average.png)

## Amplifying the invisible

`eulerian()` amplifies subtle changes that are normally invisible, after Eulerian Video Magnification (Wu et al., 2012). `mode='color'` amplifies tiny colour changes such as pulse or breathing, using a Gaussian pyramid and an ideal FFT temporal band-pass. `mode='motion'` amplifies small movements, using a Laplacian pyramid and a streaming IIR band-pass. Both passes run in low memory. Set the temporal band in Hz with `freq_low` and `freq_high`, and the gain with `amplification`.

```python
evm = mv.eulerian(mode='color', freq_low=0.83, freq_high=1.0, amplification=50)
evm = mv.eulerian(mode='motion', freq_low=0.4, freq_high=3.0, amplification=20)
evm.show()
```

![Eulerian video magnification of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/eulerian.gif)

*Eulerian video magnification: subtle changes amplified across the output video.*

## Sound and motion together

When the video has a sound track, five methods compare a performer's sound with their motion.
They return an `MgFigure` with the numbers in `.data`. What the methods measure, with a
figure for each, is on [Audio–Video Analysis](https://fourms.github.io/MGT-python/user-guide/audio-video/)
on the documentation site.

```python
mv = mg.MgVideo('/path/to/video.avi')
mv.tempo_similarity().show()        # audio tempo against motion tempo
mv.phase_synchrony().show()         # phase-locking value
mv.structure_comparison().show()    # audio and video self-similarity
mv.motion_audio_coupling().show()   # which body parts follow the sound
mv.dynamics_coupling().show()       # loudness against quantity of motion
```

## Long recordings

`motion()` and its relatives are built for a clip and for someone looking at the result.
Two of their defaults are expensive at session length, as measured on 120 s of 1080p video:

| call | time |
|---|---|
| `motion_analysis='all'`, motiongrams on | 245 s |
| `motion_analysis='qom'`, motiongrams on | 215 s |
| `motion_analysis='qom'`, motiongrams off | 62 s |

The motiongrams are about 71% of the cost and the area of motion another 12%. On a
long session, ask only for the outputs that will be used:

```python
mv = mg.MgVideo('/path/to/session.mp4')
mv.motion(motion_analysis='qom', save_motiongrams=False)
```

Motion extraction is linear in frame count, so a full 2 h 38 min session takes hours, not
days, and a short clip is a fair rehearsal for an overnight run. Long recordings open like short
ones. If an installation refuses an ordinary long MP4 with `Could not count frames. (Is this a video
file?)`, upgrade the toolbox.

Most methods stream frames through FFmpeg and read MP4 directly. The few that decode with
OpenCV convert to an `.avi` first; [AVI conversion](https://fourms.github.io/MGT-python/user-guide/video-analysis/#avi-conversion-convert) on the
documentation site lists them and says when `convert=False` is safe.

## Surveying a lot of material

Frame differencing computes displacement that an inter-frame codec has already computed
in order to compress the file. Reading these vectors back costs about as much as reading the
file, which makes it a cheap way to get a first look at hours of archive video.

```python
mv = mg.MgVideo('/path/to/session.mp4')
mv.motionvectoroverview()   # one sheet: spatial, temporal and spatio-temporal
mv.motionscape()            # the same motion at every timescale
```

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motionvectoroverview.png" width="560" alt="Motion-vector overview sheet of the bundled dancer example">

*`motionvectoroverview()` on the bundled `dancer.avi`: the amount map draws the arc the arms swept around a body that never moved its feet, and the motiongrams carry the same dance in the classic orientations. The y-motiongram holds the arm oscillations, since this dance is vertical motion, and the x-motiongram runs time downward.*

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motionscape.png" width="560" alt="Motionscape of the bundled dancer example">

*`motionscape()` on the same recording, quantity of motion at every timescale as a triangle after Craig Sapp's keyscapes. Bright columns at the base are single bursts, the dark mass around 0.7–0.8 minutes is stillness long enough to survive widening windows, and the arches show where neighbouring episodes merge.*

In the overview's direction panel, hue is the bearing, value is how much motion there was,
and saturation is directional coherence, meaning how consistently that part of the room moved
one way. Grey means the region moved, but not in any one direction, which describes most of a
room during improvisation. Coherence is under-sampled above about 1.5 Hz on 50 fps footage,
since P-frames arrive at roughly a quarter of the frame rate. That suits a body crossing a
room but not a shaking hand.

The motionscape answers a question the flat curve cannot. At what scale does this recording
stop looking like one thing? Evenly continuous material is flat all the way up. Busy patches
separated by quiet stay separate at the base and merge into one mass higher up, and the
height at which they merge is the length of the structure joining them. A row is only as
wide as the number of places a window of that length can sit, so the narrowing of the triangle
carries information and is not a frame.

On a 100-minute 1920x1080 recording, decoding takes 2.2 s per 6000 frames and
decoding *with* the vectors 2.7 s. A whole session thus takes about 5 minutes, against
roughly 24 for the same views computed one at a time, and far more for
differencing the pixels. Resolution barely affects the agreement with frame differencing
(r ≈ 0.73 at 320 wide, 0.81 at 1920). Higher frame rates help, and heavier compression does
not hurt.

The method has three limits:

- **Filter by picture type, or the signal is much worse than the codec is offering.** Against
  exact quantity of motion the magnitude correlates at r = 0.87 on P-frames alone and 0.54
  once B-frames are pooled in, because a B-frame's vectors point both ways over varying
  temporal distances. The functions here do this filtering.
- **Codec decides whether it works at all.** FFmpeg exports motion vectors for H.264 and
  MPEG-4 Part 2 and, in current builds, for nothing else. HEVC and VP9 decode perfectly and
  return *zero* vectors. Intra-only formats, such as the MJPEG in many `.avi` files, carry
  no vectors either. Convert to an H.264 source first to see them. `motionvectordata()`
  gives a warning in these cases, since zeros would read as stillness.
- **The vectors show what the encoder chose.** On a region with no detail every candidate
  vector predicts equally well, so the encoder copies whatever its neighbours used. Wherever
  the picture is flat, the field is inherited and not observed. The agreement with frame
  differencing falls in windows with little motion (median r = 0.86
  where there is motion, 0.57 where there is not).

### Which files work, measured

One 120 s window of dancing was re-encoded in the ways listed below, and the vectors were
compared against the frame difference of the same file (r on P-frames):

| codec | r | vectors |
|---|---|---|
| H.264 | 0.82 | yes |
| MPEG-4 Part 2 | 0.72 | yes |
| HEVC, VP9 | – | none exported |
| MJPEG | – | none (intra-only) |

| width | r | vector cost | frame-difference cost |
|---|---|---|---|
| 320 | 0.73 | 0.12 s | 1.11 s |
| 640 | 0.82 | 0.24 s | 2.21 s |
| 1280 | 0.80 | 0.88 s | 5.60 s |
| 1920 | 0.81 | 1.97 s | 11.57 s |

| fps | r | r against the 1920 source |
|---|---|---|
| 12 | 0.72 | 0.50 |
| 25 | 0.82 | 0.45 |
| 50 | 0.89 | 0.72 |

| CRF | 18 | 23 | 30 | 38 |
|---|---|---|---|---|
| r | 0.75 | 0.82 | 0.84 | 0.81 |

The vectors are computed on macroblocks, so the cost scales with area but the agreement does
not. More P-frames mean more of the signal, so a higher frame rate helps. Heavier compression
is if anything better. At high quality the encoder subdivides finely and spends vectors on
detail that is not motion, while at low quality it keeps large blocks that track the body.
A compressed proxy file is therefore no handicap. Across the sweep the vectors ran 5 to 25 times faster than
differencing the same file, and pooling all picture types gave r between 0.01 and 0.53
against 0.72 to 0.89 on P-frames alone.

Reading vectors as data requires PyAV (`pip install musicalgestures[motionvectors]`). Drawing
them with `motionvectors()` needs only FFmpeg.

## See also

- [Video Analysis](https://fourms.github.io/MGT-python/user-guide/video-analysis/) on the documentation site: every method with a snippet and what it returns
- [The Effects of Filtering](05-‐-The-Effects-of-Filtering): what `threshold` and `filtertype` keep and discard

## References

- Bobick, A. F., & Davis, J. W. (2001). The recognition of human movement using temporal templates. *IEEE Transactions on Pattern Analysis and Machine Intelligence*, 23(3), 257–267.
- Braun, M. (1992). *Picturing Time. The work of Etienne-Jules Marey (1830-1904)*. The University of Chicago Press.
- Griffin, D. W., & Lim, J. S. (1984). Signal estimation from modified short-time Fourier transform. *IEEE Transactions on Acoustics, Speech, and Signal Processing*, 32(2), 236–243. https://doi.org/10.1109/TASSP.1984.1164317
- Jensenius, A. R. (2006). Using motiongrams in the study of musical gestures. *Proceedings of the International Conference on New Interfaces for Musical Expression*, 499–502. https://www.duo.uio.no/handle/10852/26923
- Jensenius, A. R. (2013). Some video abstraction techniques for displaying body movement in analysis and performance. *Leonardo*, 46(1), 53–60. https://doi.org/10.1162/LEON_a_00485
- Jensenius, A. R., & Godøy, R. I. (2013). Sonifying the shape of human body motion using motiongrams. *Empirical Musicology Review*, 8(2), 73–83. http://urn.nb.no/URN:NBN:no-40244
- Muybridge, E. J. (1955). *The Human Figure in Motion*. New York: Dover Publications.
- Wu, H.-Y., Rubinstein, M., Shih, E., Guttag, J. V., Durand, F., & Freeman, W. T. (2012). Eulerian video magnification for revealing subtle changes in the world. *ACM Trans. Graph.*, 31(4), 65. http://citeseerx.ist.psu.edu/viewdoc/download?doi=10.1.1.412.9637&rep=rep1&type=pdf
