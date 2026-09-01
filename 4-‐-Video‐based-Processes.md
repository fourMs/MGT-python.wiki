For complete documentation see [Video Analysis](https://fourms.github.io/MGT-python/user-guide/video-analysis/) on the docs site.

---

How do you look at an hour of movement without watching an hour of video? By turning
the video into pictures that summarise it. A motion video keeps only what changed
between frames, so a still body disappears and a moving arm remains. A motiongram
compresses the whole recording into one image where time runs along one axis—a dancer
crossing the room draws a diagonal line, and a jump draws a spike. The methods on this
page make those pictures, and each entry says what its picture can and cannot show.

All video analysis methods are called on an `MgVideo` object and return a result you can display or chain into further methods.

## Available methods

- `motion()`—motion video + motiongrams + motion data + motion plot (returns `MgVideo`)
  - `motionvideo()`—motion video only
  - `motiondata()`—CSV data only
  - `motionplots()`—motion plot image only
  - `motiongrams()`—motiongrams only (returns `MgList`)
  - `motionscore()`—average VMAF motion score (returns `float`)
- `videograms()`—pixel intensity over time (returns `MgList`)
- `ssm()`—Self-Similarity Matrix on motiongrams (use `combine=True` for one H+V motion SSM), videograms, or audio features
- `subtract()`—background subtraction (returns `MgVideo`)
- `grid()`—frame strip preview image (returns `MgImage`)
- `history()`—overlaid past frames (returns `MgVideo`)
- `average()` / `blend()`—average or composited image (returns `MgImage`)
- `heatmap()`—where the video changes most (returns `MgImage`)
- `motiontempo()`—dominant movement tempo in Hz/BPM (returns `MgFigure`)
- `motiondescriptors()`—scalar movement descriptors from the quantity-of-motion signal: motion energy, smoothness (SPARC—spectral arc length), entropy, and spectral descriptors (dominant frequency + spectral centroid) (returns `MgFigure`)
- `motionvectors()`—codec motion-vector visualisation, drawn as arrows (returns `MgVideo`)
- `motionvectordata()`—the same vectors as numbers, one row per frame
- `motionvectoroverview()`—every motion-vector view on one sheet, from a single decode (returns `MgFigure`)
- `motionscape()`—quantity of motion at every timescale at once, as a triangle: short windows at the base, one whole-recording window at the apex, after Craig Sapp's keyscapes (returns `MgFigure`)

  <img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motionvectoroverview.png" width="560" alt="Motion-vector overview sheet of the bundled dancer example">

  *`motionvectoroverview()` on the bundled `dancer.avi`: the amount map draws the arc the arms swept around a body that never moved its feet, and the motiongrams carry the same dance in the classic orientations—the y-motiongram holds the arm oscillations, since this dance is vertical movement, and the x-motiongram runs time downward.*

  <img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motionscape.png" width="560" alt="Motionscape of the bundled dancer example">

  *`motionscape()` on the same recording: bright columns at the base are single bursts, the dark mass around 0.7–0.8 minutes is stillness long enough to survive widening windows, and the arches show where neighbouring episodes merge.*
- `motionvectorhistory()`—where motion went, coloured by direction (returns `MgImage`)
- `motionvectorgrams()`—motiongrams from the vectors (returns `MgList`)
- `motionvectorwaterfall()`—motion profiles cascading through time (returns `MgFigure`)
- `eulerian()`—Eulerian Video Magnification, `mode='color'`/`'motion'` (returns `MgVideo`)
- `sonomotiongram()`—sonification of the motiongram (returns `MgAudio`)
- `pose_timeline()`—postures and trajectories over time: `view='strip'` for postures at regular instants with a fading history behind each (`trajectories='traces'`), `view='room'` for skeletons where they stood, `view='bands'` for joint angles per body region so a held posture reads as a flat band (returns `MgFigure`); documented with renders on [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture)
- `plate()`—the empty room, as a median over sampled frames spread across the recording (returns `MgImage`)
- `multishot()`—chronophotography: many moments of the recording in one picture. Moments chosen for spatial separation on a median `room_plate` by default, so bodies do not land on top of each other; `select='even'`, `background='average'` and `colorize=True` give the evenly-sampled, time-tinted picture `stroboscope()` used to make; `animate=True` writes a looping GIF of the build-up, one body per frame in time order (returns `MgImage`)
- `stroboscope()`—deprecated, delegates to `multishot()`, removed at 2.0

  <img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_multishot.png" width="420" alt="Multishot chronophotograph of the bundled dancer example">

  *`multishot(n_bodies=6)` on the bundled `dancer.avi`. A dancer who stays on one spot turns the selection loose on the gesture instead of the floor—a Marey-style chronophotograph of the arms. A subject who travels reads as separate figures across the room.*
- `silhouette_waterfall()`—silhouette projection stacked over time; `axes=False` for a clean render (returns `MgFigure`)
- `motionhistory()`—Motion History Image, recency of motion (returns `MgImage`)
- `spacetime_volume()`—3D (x, y, t) silhouette point cloud (returns `MgFigure`)
- `pose()`, `pose_waterfall()`, `pose_segments()`, `pose_center()`, `pose_distance()`—skeleton estimation and the plots derived from it, documented with their options and renders on [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture)
- `flow.sparse()`—sparse optical flow (returns `MgVideo`)
- `flow.dense()`—dense optical flow (returns `MgVideo`)
- `blur_faces()`—face anonymisation (returns `MgVideo`)
- `warp_audiovisual_beats()`—beat-aligned video (returns `MgVideo`)
- `directograms()`—motion direction histogram (returns `MgFigure`)
- `impacts()`—visual onset envelopes (returns `MgFigure`)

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
decoding *with* the vectors 2.7 s, so a whole session is about five minutes—against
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
  return *zero* vectors. `motionvectordata()` warns rather than handing back zeros that read
  as stillness.
- **It measures the encoder, not the scene.** On a region with no detail every candidate
  vector predicts equally well, so the encoder copies whatever its neighbours used. Expect
  the field to be inherited rather than observed wherever the picture is flat, and the
  agreement with frame differencing to fall in windows with little movement (median r = 0.86
  where there is motion, 0.57 where there is not).

Reading vectors as data needs PyAV—`pip install musicalgestures[motionvectors]`. Drawing
them with `motionvectors()` needs only FFmpeg.

## Audio–movement analysis

These `MgVideo` methods compare a single performer's sound with their movement (the video must have an audio track). Each returns an `MgFigure` with numeric results in `.data`; most also save a CSV.

- `tempo_similarity()`—audio tempo vs. movement tempo: BPM, ratio + nearest harmonic, cross-correlation peak/lag, zero-lag correlation
- `phase_synchrony(fmin=0.5, fmax=4.0)`—band-passes audio onset + movement QoM to the tempo band and compares instantaneous phases (Hilbert); reports the phase-locking value (PLV, 0–1) + a polar phase-difference histogram
- `structure_comparison(n=200)`—audio self-similarity matrix (MFCC) vs. movement SSM (frame appearance) + absolute difference map; structural-agreement score
- `body_audio_coupling()`—correlates each pose marker's speed with the audio onset envelope; body map + ranked bar chart + CSV
- `dynamics_coupling(max_lag=2.0)`—audio loudness (RMS) vs. quantity of motion; zero-lag and best-lag correlation; overlay + scatter

```python
mv = mg.MgVideo('/path/to/video.avi')
mv.tempo_similarity().show()
mv.phase_synchrony().show()
mv.structure_comparison().show()
mv.body_audio_coupling().show()
mv.dynamics_coupling().show()
```

![Audio–movement tempo similarity](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/tempo_similarity.png)

![Audio–movement phase synchrony](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/phase_synchrony.png)

![Audio vs. movement structure comparison](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/structure_comparison.png)

![Per-body-part audio coupling](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/body_audio_coupling.png)

![Audio loudness vs. movement quantity coupling](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dynamics_coupling.png)
