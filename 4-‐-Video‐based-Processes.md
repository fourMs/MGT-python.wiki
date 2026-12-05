For complete documentation see [Video Analysis](https://fourms.github.io/MGT-python/user-guide/video-analysis/) on the docs site.

---

How do you look at an hour of movement without watching an hour of video? By turning
the video into pictures that summarise it. A motion video keeps only what changed
between frames, so a still body disappears and a moving arm remains. A motiongram
compresses the whole recording into one image where time runs along one axis: a dancer
crossing the room draws a diagonal line, and a jump draws a spike. The methods on this
page make those pictures, and each entry says what its picture can and cannot show.

All video analysis methods are called on an `MgVideo` object and return a result you can display or chain into further methods.

## Available methods

- `motion()`: motion video + motiongrams + motion data + motion plot (returns `MgVideo`)
  - `motionvideo()`: motion video only
  - `motiondata()`: CSV data only
  - `motionplots()`: motion plot image only
  - `motiongrams()`: motiongrams only (returns `MgList`)
  - `motionscore()`: average VMAF motion score (returns `float`)
- `videograms()`: pixel intensity over time (returns `MgList`)
- `ssm()`: Self-Similarity Matrix on motiongrams (use `combine=True` for one H+V motion SSM), videograms, or audio features
- `subtract()`: background subtraction (returns `MgVideo`)
- `grid()`: frame strip preview image (returns `MgImage`)
- `history()`: overlaid past frames (returns `MgVideo`)
- `average()` / `blend()`: average or composited image (returns `MgImage`)
- `heatmap()`: where the video changes most (returns `MgImage`)
- `motiontempo()`: motion tempo in Hz/BPM, estimated in windows with the encoder's keyframe rhythm removed first, with its spread and its course over time; NaN when the motion has no tempo (returns `MgFigure`); see [The encoder's rhythm](#the-encoders-rhythm) below
- `motion_levels()` and `motion_tempogram()`: every periodicity in the motion at once, from a repeated passage to the hands, with strength, steadiness and metrical family, and its picture over time beside the sound's; see [Several levels at once](#several-levels-at-once) below
- `motiondescriptors()`: scalar motion descriptors from the quantity-of-motion signal: motion energy, smoothness (SPARC, spectral arc length), entropy, and spectral descriptors (dominant frequency + spectral centroid) (returns `MgFigure`)
- `motionvectors()`: codec motion-vector visualisation, drawn as arrows (returns `MgVideo`)
- `motionvectordata()`: the same vectors as numbers, one row per frame
- `motionvectoroverview()`: every motion-vector view on one sheet, from a single decode (returns `MgFigure`)
- `motionscape()`: quantity of motion at every timescale at once, as a triangle: short windows at the base, one whole-recording window at the apex, after Craig Sapp's keyscapes (returns `MgFigure`)

  <img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motionvectoroverview.png" width="560" alt="Motion-vector overview sheet of the bundled dancer example">

  *`motionvectoroverview()` on the bundled `dancer.avi`: the amount map draws the arc the arms swept around a body that never moved its feet, and the motiongrams carry the same dance in the classic orientations: the y-motiongram holds the arm oscillations, since this dance is vertical movement, and the x-motiongram runs time downward.*

  <img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motionscape.png" width="560" alt="Motionscape of the bundled dancer example">

  *`motionscape()` on the same recording: bright columns at the base are single bursts, the dark mass around 0.7–0.8 minutes is stillness long enough to survive widening windows, and the arches show where neighbouring episodes merge.*
- `motionvectorhistory()`: where motion went, coloured by direction (returns `MgImage`)
- `motionvectorgrams()`: motiongrams from the vectors (returns `MgList`)
- `motionvectorwaterfall()`: motion profiles cascading through time (returns `MgFigure`)
- `eulerian()`: Eulerian Video Magnification, `mode='color'`/`'motion'` (returns `MgVideo`)
- `sonomotiongram()`: sonification of the motiongram (returns `MgAudio`)
- `pose_timeline()`: postures and trajectories over time: `view='strip'` for postures at regular instants with a fading history behind each (`trajectories='traces'`), `view='room'` for skeletons where they stood, `view='bands'` for joint angles per body region so a held posture reads as a flat band (returns `MgFigure`); documented with renders on [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture)
- `plate()`: the empty room, as a median over sampled frames spread across the recording (returns `MgImage`)
- `multishot()`: chronophotography, many moments of the recording in one picture. Moments chosen for spatial separation on a median `room_plate` by default, so bodies do not land on top of each other; `select='even'`, `background='average'` and `colorize=True` give the evenly-sampled, time-tinted picture; `animate=True` writes a looping GIF of the build-up, one body per frame in time order (returns `MgImage`)
- `stroboscope()`: deprecated, delegates to `multishot()`, removed at 2.0

  <img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_multishot.png" width="420" alt="Multishot chronophotograph of the bundled dancer example">

  *`multishot(n_bodies=6)` on the bundled `dancer.avi`. A dancer who stays on one spot turns the selection loose on the gesture instead of the floor, a Marey-style chronophotograph of the arms. A dancer who travels reads as separate figures across the room.*
- `silhouette_waterfall()`: silhouette projection stacked over time; `axes=False` for a clean render (returns `MgFigure`)
- `time_composite()`: where motion was, coloured by when: one image with a colour bar for time (returns `MgFigure`)
- `activity_raster()`: when each person or body region was active, one labelled row each (returns `MgFigure`)
- `folded()`: the quantity of motion cut at a period and stacked, one period per row (returns `MgFigure`)
- `slitscan()`: one pixel column or row of every frame, side by side over time (returns `MgFigure`); these four are described under [Where, when, or both](#where-when-or-both) below
- `silhouette_panels()`: one person as a dark silhouette in a row of numbered, timed panels under one crop, with what the person holds (returns `MgImage`); see [Silhouette panels](#silhouette-panels) below
- `motionhistory()`: Motion History Image, recency of motion (returns `MgImage`)
- `spacetime_volume()`: 3D (x, y, t) silhouette point cloud (returns `MgFigure`)
- `pose()`, `pose_waterfall()`, `pose_segments()`, `pose_center()`, `pose_distance()`: skeleton estimation and the plots derived from it, documented with their options and renders on [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture)
- `flow.sparse()`: sparse optical flow (returns `MgVideo`)
- `flow.dense()`: dense optical flow (returns `MgVideo`)
- `blur_faces()`: face anonymisation (returns `MgVideo`)
- `warp_audiomotion_beats()`: beat-aligned video (returns `MgVideo`)
- `directograms()`: motion direction histogram (returns `MgFigure`)
- `impacts()`: visual onset envelopes (returns `MgFigure`)

## Quick example

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')

motion_video = mv.motion()
motion_video.show()
mv.show(key='horizontal')    # y-motiongram

motiongrams = mv.motiongrams()
motiongrams[0].show()   # horizontal
motiongrams[1].show()   # vertical
motiongrams.show(key='vertical')   # select a panel by orientation
```

## Motiongrams and videograms

The motiongram collapses each motion frame onto one axis and stacks the result over time. The y-motiongram collapses every frame onto the y-axis and flows left to right, so vertical motion draws waves. The x-motiongram collapses onto the x-axis and stacks top to bottom, so horizontal travel draws a diagonal.

![y-motiongram of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motiongram_h.png)

*y-motiongram: vertical motion collapsed onto the y-axis, flowing left to right over time.*

![x-motiongram of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motiongram_v.png)

*x-motiongram: horizontal motion collapsed onto the x-axis, stacked top to bottom over time.*

Videograms apply the same collapsing to the source frames directly, without first computing frame differences. They show the full scene content over time rather than motion only, so a still body remains a steady band instead of disappearing. Use motiongrams to study motion, and videograms to study what the camera saw.

```python
videograms = mv.videograms()    # returns MgList[MgImage, MgImage]
videograms.show(key='horizontal')
```

Two methods build on the motiongram. `sonomotiongram()` turns it back into sound: the matrix is treated as a magnitude spectrogram—spatial position becomes frequency, motion intensity becomes amplitude—and resynthesised to audio with an inverse STFT (Griffin–Lim). It returns an `MgAudio`, so the result can be played or analysed like any other audio. `ssm()` compares each column of a motiongram or videogram against all the others, so periodic motion appears as stripes parallel to the diagonal; `combine=True` folds both axes of motion into a single matrix.

## One image from a whole clip: density and recency

Three methods compress a whole recording into a single image, and they look similar until you ask whether time order matters.

- `average()`—an alias for `blend(component_mode='average')`—is the pixel-wise mean of every frame, a long-exposure of the whole scene.
- `heatmap()` accumulates the absolute frame-to-frame difference into a colour-mapped image, so hot regions mark where the most change happened. By default the heat is overlaid on a dimmed average frame for spatial context.
- `motionhistory()` renders a Motion History Image (MHI), where brightness encodes when motion last happened: recent motion is bright and older motion fades.

| Visualisation | Each pixel encodes | Time order |
|---|---|---|
| `heatmap()` and `motion().average()` | how much motion happened there (density) | order-independent; reversing the frames gives the same image |
| `motionhistory()` | when motion last happened there (recency) | order-dependent; reversing the video inverts the image |

A concrete example makes the difference clear. A dancer crosses the frame from left to right. `heatmap()` draws a uniformly bright band along the whole path, and you cannot tell which way they went. `motionhistory()` draws a gradient along the path, dark where they were early and bright where they were recently, so the direction of travel can be read from the still image.

![Motion heatmap of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/heatmap.png)

*Heatmap: accumulated frame-to-frame difference, overlaid on the dimmed average frame.*

![Motion History Image of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motionhistory.png)

*Motion History Image: brightness encodes how recently motion happened at each pixel.*

`motionhistory()` decays old motion over a window so the image does not blow out: `decay` sets how long a mark persists as a fraction of the clip, `threshold` sets the motion sensitivity, and `blur` suppresses speckle. `normalize` defaults to `False` because the MHI is already built in the 0–1 range; when the final frames are static, normalising amplifies faint residual trails and over-brightens the image. Note that `motion()` applies your `threshold` and `filtertype` when defining motion, whereas `motionhistory()` uses its own internal frame-difference threshold, so what counts as motion can differ slightly between the two.

Related but different: `history()` produces a video where each frame carries a trail of the last `history_length` frames, rather than a single whole-clip image. Applying it to a motion video—`mv.motionvideo().history()`—emphasises the motion traces.

## Cleaner silhouettes

`silhouette_waterfall()` and `spacetime_volume()` extract silhouettes with MediaPipe selfie segmentation when it is available, and otherwise by background subtraction against the average frame, which works best for static-camera recordings. Control the extraction with `method='auto'`, `'mediapipe'` or `'bgsub'`. The two methods share the cleanup knobs: raise `threshold` to reject background noise, tune the morphological `kernel_size`, and set `keep_largest=True` to keep only the person's blob. If a result looks washed out, these are the knobs to reach for.

```python
mv.silhouette_waterfall(n_samples=40, threshold=0.15, keep_largest=True).show()
mv.silhouette_waterfall(axes=False).show()   # clean render, no axes or labels
```

![Silhouette waterfall of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/silhouette_waterfall.png)

*Silhouette waterfall: the silhouette profile cascading along a time axis in 3D.*

The space-time pictures complement each other: `spacetime_volume()` shows the body moving through space over time, the waterfall shows spatial occupancy flowing over time, and the MHI compresses the recency of motion into one frame. `multishot()` segments differently, with its own note on [The Effects of Filtering](5-‐-The-Effects-of-Filtering).

## Silhouette panels

`silhouette_panels()` shows one person at regular intervals as a row of panels, the layout of Eadweard Muybridge's plates of human and animal locomotion: each panel is one instant, numbered and timed, with the person as a dark silhouette on a paper-coloured ground. All panels share one crop, so a step to the side shows as a change of place.

```python
mv.silhouette_panels(n_panels=12).show()                         # evenly spread over the recording
mv.silhouette_panels(start=65, step=0.5, n_panels=24, cols=12)   # two rows, half a second apart
mv.silhouette_panels(times=[3.0, 7.5, 12.0], landmarks=True)     # chosen instants, with a stick figure
```

![Silhouette panels of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_silhouette_panels.png)

*`silhouette_panels(n_panels=8)` on the bundled `dancer.avi`, with pose landmarks drawn on the silhouettes.*

With `held=True`, which is the default here, the silhouette includes what the person holds. A person segmentation ends at the body, so the instrument is found another way: whatever differs from the empty room (`room_plate`) inside a box around the person, and touches the body or sits next to it, is added. `silhouette_waterfall()` and `spacetime_volume()` take the same option. The functions behind it take arrays and work with any segmenter: `held_silhouette(person, frame, plate)` returns the combined mask, `held_axis(person, frame, plate)` returns the object's long axis as `(x1, y1, x2, y2)` or `None`, and `held_axes(video)` gives that line for every frame.

What it assumes:

- A fixed camera and one person. Where several people are in shot, the largest is taken.
- An object that differs from the room behind it.
- An empty room plate. A performer who stands on one spot for most of the recording is partly in the plate, the silhouette then takes in a rim along the body, and `held_axis` can return a line for a person who holds nothing (about 15% of frames on the bundled dancer). Check a few frames before trusting the lines.

A panel in which no person is found stays empty and is counted: the returned image's `data` has `found` (one boolean per panel) and `n_empty`, and a warning states the number. When no panel holds a person, an error says so.

## Where, when, or both

A picture of motion answers one of three questions. Spatial: where in the frame was the motion? Temporal: when was there motion, and does it repeat? Spatial-temporal: where along one axis, at each moment? The heatmap and the motion history image are spatial, the motion plots are temporal, and motiongrams and videograms are spatial-temporal. Four more pictures fill in the three:

```python
mv.time_composite()                        # spatial: where, coloured by when
mv.activity_raster()                       # temporal: body regions over time
mv.folded(period=21.3)                     # temporal: one period per row
mv.slitscan(axis='x', position='motion')   # spatial-temporal: one pixel column over time
```

**Spatial: `time_composite()`.** Each moment of the recording has a hue, early to late, and every pixel that moved is painted in the hue of the moment it moved, as bright as it moved strongly, over the dimmed average frame. Where a pixel moved more than once the strongest moment wins, so a performer who stays in one place does not end up painted in the colour of the last seconds; `combine='latest'` lets the last moment win, which suits somebody crossing the room once. `mask=` takes a `MaskTrack` or a silhouette function, so that only one person's motion is coloured.

![Time-coloured composite of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_time_composite.png)

*`time_composite()` on the bundled `dancer.avi`: the arm sweeps of the first 20 seconds in purple, those of the end in yellow.*

**Temporal: `activity_raster()`.** One row per body region (head, torso, arms, hands, legs, from pose landmarks) or one row per person (pass a `MaskTrack` as `track`), time along the axis, colour for how much that row moved. Each row is scaled to its own range by default, since hands move faster than a torso and a near person fills more pixels than a far one; `scale='shared'` compares amounts. A missing measurement is drawn in grey and not as zero. `activity_raster(values, times, labels)` draws any `(frames, rows)` array.

![Activity raster of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_activity_raster.png)

*`activity_raster()` on the bundled `dancer.avi`.*

**Temporal: `folded()`.** The quantity of motion is cut at a period and stacked with one period per row, so that what repeats lines up vertically: a steady pulse is a straight vertical band, and a period that differs from the folding period is a slant. Give `period` in seconds, or leave it out and it is estimated: `search='tempo'` (the default) looks for a steady pulse, `search='slow'` for a passage that comes round again. When there is no clear period, an error says so and asks for one.

![Folded view of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_folded.png)

*`folded(period=21.3)` on the bundled `dancer.avi`, a recording with no tempo and one slow repetition: the same music comes three times, and each row is one time through. The bright bands in the second half of each row are where the three line up.*

`search='slow'` looks for such a repetition, tens of seconds long, in the autocorrelation of the smoothed signal, and accepts it only when it is stronger than a signal of the same smoothness reaches by chance. Three cycles are little evidence: in the dancer the sound repeats plainly and the motion follows at the same period, weakly, so the period of the picture comes from the loudness of the sound. The pianist is the opposite case, a recording with several simultaneous levels and no repetition, and `motion_tempogram()` is the picture for it. Both videos are described on the [examples page](https://fourms.github.io/MGT-python/examples/#the-two-example-videos).

**Spatial-temporal: `slitscan()`.** One pixel column (`axis='x'`) or row (`axis='y'`) of every frame is kept, in colour, and the lines are laid side by side, as in strip photography. A videogram averages across the frame, so everything leaves a blurred trace; the slit keeps one line sharp and shows only what crosses it. Put the line at a pixel, at the strongest motion (`position='motion'`), or on a tracked point with `follow=` (a `MaskTrack` or pose landmarks), so that it stays on the performer.

![Slit-scan of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_slitscan.png)

*`slitscan(axis='x', position='motion')` on the bundled `dancer.avi`: the frame's height against 63 seconds.*

All four read the video in one pass with constant memory and sample a long recording, so they work from a few seconds to an hour.

## The encoder's rhythm

Frame differences of a compressed video carry a rhythm that is not motion. An encoder places a keyframe at a fixed interval, often every 12 frames, and the frame difference jumps there; a frame-rate conversion repeats a frame at a fixed interval, and the difference to a repeated frame is nearly zero. Both are periodic and lie where human tempo is looked for. In the raw quantity of motion of the bundled `dancer.avi` the strongest component is at 125 per minute, which is its keyframe every 12 frames at 25 frames a second, and in that of `pianist.avi` it is at 300 per minute, a near-repeated frame every sixth.

`motiontempo()` therefore removes what repeats on an exact frame lattice before it estimates. It then estimates the tempo in windows of 12 s, because played and danced tempo moves by phrase and one spectrum over a whole recording smears a moving tempo, and it reports a tempo when half of the windows agree with their median to within 8%. Half, because a tempo that fluctuates with its phrases often has a third of its windows off the median, and a recording without a tempo stays below; for a recording of a minute or two, raise `min_share` when a false tempo costs more than a missed one:

```python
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

The pianist comes out at 109 per minute, beside 112 for its sound; the dancer, who moves fluently to sound without a pulse, comes out with no tempo, which is the right answer and not a failure. `tempo_similarity()` uses the same estimate, and `folded()`, `beat_statistics(source='motion')`, `phase_synchrony()` and `dynamics_coupling()` read the same cleaned signal. Cleaning is an analysis step: the quantity of motion that `motion()` writes to its data file is left as measured.

## Several levels at once

Music runs at several temporal levels at the same time, and that is a property of music, not a fault of the measurement. The hands subdivide the beat, beats group into bars and bars into phrases, and a passage may come round again after half a minute. `motiontempo()` reports one of these levels, the one strongest in most windows of the beat range. `motion_levels()` lists all of them, from tens of seconds down to eight per second, and promotes none to the tempo:

```python
levels = mv.motion_levels()          # compared with the recording's sound by default
for level in levels['levels']:
    print(level['rate'], level['period'], level['presence'], level['significant'],
          level['frame_locked'], level['supported'], level['family'], level['ratio'])
mv.motion_tempogram().show()         # the picture, with the sound's beneath
```

Each level has its rate (per minute) and period, its strength against a stated null, its presence (the share of windows in which it stands out), a flag when it falls on the encoder's frame lattice or one of its harmonics, and whether the recording's sound has it too. Levels at 3/2, 2, 3 and 4 times each other form one metrical family. From 20 per minute up the signal is read in the windows `motiontempo()` uses, and the null is signals with the same broad spectrum and random phases; below that, a level is a peak of the autocorrelation, as for `folded(search='slow')`.

![Motion tempogram of the bundled pianist example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pianist_motion_tempogram.png)

*`motion_tempogram()` on the bundled `pianist.avi`: the motion above, the sound beneath, time along and rate up on a logarithmic axis. The beat near 113 per minute (111 in the sound) and levels at twice and three times it, one family.*

The pianist is a recording with several simultaneous levels, and that is what music is like: the beat, and the faster motion of the hands at twice and three times it. The faster levels are weaker in the motion than in the sound, present in 14% and 23% of the windows, and the sound has them above chance. The dancer has no level in the beat range and one slow level, the music's repetition at 21 s, which is plain in the sound and which the motion follows only weakly, below what its own smoothness reaches by chance.

Two numbers elsewhere are not levels. `beat_statistics(source='motion')` reports the rate of its motion onsets, 191.5 per minute on the pianist: a count of the peaks its detector accepts, which signals with the same spectrum and no order exceed (211 to 234). `motiondescriptors()` reports the largest bin of the whole recording's spectrum, 21.0 per minute for the dancer and 13.5 for the pianist: motion has more power the slower it is, and signals with the same broad spectrum and no order put theirs below 30 per minute nearly every time.

## Amplifying the invisible

`eulerian()` amplifies subtle changes that are normally invisible, after Wu and colleagues' Eulerian Video Magnification (SIGGRAPH 2012). `mode='color'` amplifies tiny colour changes such as pulse or breathing, using a Gaussian pyramid and an ideal FFT temporal band-pass. `mode='motion'` amplifies small movements, using a Laplacian pyramid and a streaming IIR band-pass. Both passes run in low memory. Set the temporal band in Hz with `freq_low` and `freq_high`, and the gain with `amplification`.

```python
evm = mv.eulerian(mode='color', freq_low=0.83, freq_high=1.0, amplification=50)
evm = mv.eulerian(mode='motion', freq_low=0.4, freq_high=3.0, amplification=20)
evm.show()
```

![Eulerian video magnification of the bundled dancer example](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/eulerian.gif)

*Eulerian video magnification: subtle changes amplified across the output video.*

## MP4 input and AVI conversion

Most analysis methods stream frames straight through FFmpeg and run on any container, MP4 included. A few methods that decode frame-by-frame with OpenCV first convert the input to an all-intra MJPEG `.avi`, cached once, for frame-accurate decoding: `flow.dense()`, `flow.sparse()`, `directograms()`, `impacts()` and `history_cv2()`. If your MP4 decodes reliably, pass `convert=False` to skip the conversion; it is faster and writes no extra file. `pose()` is different: its `convert` defaults to `None`, meaning auto. The MediaPipe backend reads the source file directly, while the OpenPose backends still convert. Outputs keep the source container, so an mp4 in gives an mp4 out.

## Long recordings

`motion()` and its relatives are built for a clip and for someone looking at the result, and
two of their defaults are expensive at session length. Measured on 120 s of 1080p:

| call | time |
|---|---|
| `motion_analysis='all'`, motiongrams on | 245 s |
| `motion_analysis='qom'`, motiongrams on | 215 s |
| `motion_analysis='qom'`, motiongrams off | 62 s |

The motiongrams are about 71 per cent of the cost and the area of motion another 12, so on a
long session ask only for what you will read:

```python
mv = mg.MgVideo('/path/to/session.mp4')
mv.motion(motion_analysis='qom', save_motiongrams=False)
```

Two things worth knowing before starting an overnight run. Motion extraction is
linear in frame count, so a full 2 h 38 min session costs hours, not days, and a short
clip is a fair rehearsal for a long one. And long recordings open like short ones; if an
installation refuses an ordinary long MP4 with `Could not count frames. (Is this a video
file?)`, the release is old and upgrading is the fix.

## Surveying a lot of material

Frame differencing computes displacement that an inter-frame codec has already computed
in order to compress the file. Reading its answer back is close to the cost of reading the
file, so it is the cheap way to get a first look at hours of archive video.

```python
mv = mg.MgVideo('/path/to/session.mp4')
mv.motionvectoroverview()   # one sheet: spatial, temporal and spatio-temporal
mv.motionscape()            # the same motion at every timescale
```

Measured on a 100-minute 1920x1080 recording: decoding takes 2.2 s per 6000 frames and
decoding *with* the vectors 2.7 s, so a whole session is about five minutes, against
roughly twenty-four for the same views computed one at a time, and far more for
differencing the pixels. Resolution barely affects the agreement with frame differencing
(r ≈ 0.73 at 320 wide, 0.82 at 1920), higher frame rates help, and heavier compression does
not hurt.

Three things to know before relying on it:

- **Filter by picture type, or the signal is much worse than the codec is offering.** Against
  exact quantity of motion the magnitude correlates at r = 0.87 on P-frames alone and 0.54
  once B-frames are pooled in, because a B-frame's vectors point both ways over varying
  temporal distances. The functions here do this for you.
- **Codec decides whether it works at all.** FFmpeg exports motion vectors for H.264 and
  MPEG-4 Part 2 and, in current builds, for nothing else: HEVC and VP9 decode perfectly and
  return *zero* vectors. Intra-only formats, such as the MJPEG in many `.avi` files, carry
  no vectors either; convert to an H.264 source first to see them. `motionvectordata()`
  warns rather than handing back zeros that read as stillness.
- **It measures the encoder, not the scene.** On a region with no detail every candidate
  vector predicts equally well, so the encoder copies whatever its neighbours used. Expect
  the field to be inherited rather than observed wherever the picture is flat, and the
  agreement with frame differencing to fall in windows with little motion (median r = 0.86
  where there is motion, 0.57 where there is not).

Reading vectors as data needs PyAV: `pip install musicalgestures[motionvectors]`. Drawing
them with `motionvectors()` needs only FFmpeg.

## Audio–motion analysis

These `MgVideo` methods compare a single performer's sound with their movement (the video must have an audio track). Each returns an `MgFigure` with numeric results in `.data`; most also save a CSV.

- `tempo_similarity()`: audio tempo vs. motion tempo: BPM, ratio + nearest harmonic, cross-correlation peak/lag, zero-lag correlation
- `phase_synchrony(fmin=0.5, fmax=4.0)`: band-passes the audio onset envelope + quantity of motion to the tempo band and compares instantaneous phases (Hilbert); reports the phase-locking value (PLV, 0–1) + a polar phase-difference histogram
- `structure_comparison(n=200)`: audio self-similarity matrix (MFCC) vs. video SSM (frame appearance) + absolute difference map; structural-agreement score
- `motion_audio_coupling()`: correlates each pose marker's speed with the audio onset envelope; body map + ranked bar chart + CSV
- `dynamics_coupling(max_lag=2.0)`: audio RMS level vs. quantity of motion; zero-lag and best-lag correlation; overlay + scatter

```python
mv = mg.MgVideo('/path/to/video.avi')
mv.tempo_similarity().show()
mv.phase_synchrony().show()
mv.structure_comparison().show()
mv.motion_audio_coupling().show()
mv.dynamics_coupling().show()
```

![Audio–motion tempo similarity](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/tempo_similarity.png)

![Audio–motion phase synchrony](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/phase_synchrony.png)

![Audio vs. video structure comparison](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/structure_comparison.png)

![Per-body-part motion–audio coupling](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/body_audio_coupling.png)

![Audio RMS level vs. quantity of motion](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dynamics_coupling.png)


## A fan of moments through a recording

`multishot()` with `select="even"`, `colorize=True` and `opacity=0.3` lays twenty evenly spaced
moments of a performer, each masked and tinted by time, at low opacity over the average image:
posture and the angle of an instrument across a whole recording become a fan of silhouettes.
`contact_sheet()` with a list of times and `columns=4` shows the same moments plainly. When the
frame cuts the performer (feet below it), `allow_edge=True` keeps them.

## The typical frame and the use of space

`typical_frame(video, start, end)` samples 200 frames evenly over a stretch and returns the
medoid: the real frame closest to the per-pixel median of the samples, so the usual posture,
sharp, where `average_image()` gives a blur. It also returns two occupancy maps. `occupancy`
is the share of samples in which the body covers each pixel (MediaPipe person segmentation;
with `segmenter="plate"` only what moves is found, since a performer who stays put is in the
median). `motion_occupancy` is the share of samples in which a pixel outside the body changes
over `motion_step` seconds, with a threshold relative to each pair's noise so that slow changes
of daylight do not count: for a trombonist this is the slide's reach, which the body mask leaves
out, and it also catches anything else that moves.

`draw_typical(result)` draws the body as yellow contours (5%, 25% and 50% of the time), the
motion layer as cyan contours (5% and 20%), a white outline of everything reached and a small
key; `style="heat"` lays the maps over the frame as colour instead, which tints the person and
reads less clearly. The core is the person, the halo their reach.

```python
import musicalgestures as mg
r = mg.typical_frame("performance.mp4", 60, 900, width=640, n_frames=200, hwaccel="cuda")
img = mg.draw_typical(r)            # RGB
```

