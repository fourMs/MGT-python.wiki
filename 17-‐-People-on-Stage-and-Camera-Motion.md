# People on Stage and Camera Motion

A concert video answers two questions that no motion measure can: **how many people are
performing**, and **is the picture moving because they move, or because the camera does**.
Both are read from the video alone, and both are cheap once the recording has been
walked through once.

## Who is on stage

```python
import musicalgestures as mg

det = mg.detect_people("concert.mp4", fps=1.0)      # person boxes, once per second (ultralytics extra)
mg.performer_count(det, start_s=378, end_s=668)      # {'estimate': 1, 'median': 1, 'max': 1, 'frames': 290, ...}
```

A person detector finds the audience too: heads and shoulders in the lower part of the
frame, cut off by the bottom edge. Performers stand or sit on a raised stage, so their
heads are in the upper half of the picture. `on_stage` keeps those boxes and drops the
rest; that one geometric fact separates the two well enough in an ordinary hall. The
detections are plain dicts with normalised box coordinates, so they cache as JSON next to
the recording and any span can be counted later without re-running the detector.

An operated camera rarely shows everyone at once, so a span is summarised by a high
percentile of its per-frame counts (the wide shots), and the median and maximum are
reported beside it so the variation in framing stays visible.

## Camera cuts and pan/tilt/zoom

```python
cam = mg.camera_motion("concert.mp4")               # runs on a 2 fps proxy, about a minute per hour
cam["summary"]                                      # {'still': 0.86, 'moving': 0.14, 'cut': 0.002}
cam["cuts"], cam["shots"]                           # cut times and the spans between them
mg.still_runs(cam, 378, 668)                        # the framings: still runs between moves and cuts
mg.camera_state_at(cam, [400.0, 401.0])             # 'still' | 'moving' | 'cut' at those times
```

Between consecutive frames of the proxy, ORB features and a partial-affine RANSAC fit give
a translation, a scale change and an inlier count. Consistent geometry with a shift or a
zoom is a camera move; no consistent geometry together with a large change of the picture
is a cut; everything else is still. Two things follow:

1. **Motion without the camera.** Mask the seconds where the camera moved or cut before
   summarising quantity of motion, a motiongram or an envelope. Otherwise the biggest
   "gesture" in a piece is a pan.
2. **Counting per framing.** `performer_count(det, a, b, camera=cam)` changes the unit to a
   *framing*, a still run of at least ten seconds. Each framing gets the 75th percentile of
   its counts, and the widest framing is the estimate, the tightest the `low` value.

On an IMV concert with a moving camera (14 % of the time moving, 25 cuts) the framing rule
was exact for a solo pianist, a guitar-and-bass duo and a five-piece band, where the plain
percentile had counted the audience in the band's wide shot as two more performers. A
seventeen-voice choir came out as seven: singers occlude each other, and no rule about
boxes fixes that. Say so when you report the number.

## Lecture halls

A lecture or a defence differs from a concert in two ways. There is no raised stage, so the
audience filter has nothing to key on: pass `head_below=1.0, cut_head_below=1.0` to switch it
off. And the widest framings show the hall and the projected slides, whose figures are not the
speakers, so count the *typical* framing instead of the widest:
`performer_count(det, a, b, camera=cam, stat="typical")` takes the median over framings. On a
PhD defence this gave 1, 1, 2, 2 for the trial lecture, the introduction and the two opponent
discussions, where the widest framing had counted the figures in the slides.

A 36 GB 1080p50 recording decodes on the GPU when the ffmpeg input options are passed through:
`detect_people(video, ffmpeg_input_args=["-hwaccel", "cuda"])`, and the same for `camera_motion`.

## What to distrust

- The stage filter assumes a raised stage and a camera at or below head height in the
  hall. A camera on the balcony puts the audience's heads high in the frame and the filter
  no longer separates them.
- `camera_motion` was tuned on a tripod-mounted PTZ camera. A handheld camera is "moving"
  almost all the time, which is correct but leaves few framings to count in.
- `extract_tracks` writes both kinds now: `motiongram_v.u1` (means of the motion frame) and
  `videogram_v.u1` (means of the picture); before the fix of #383 the motion means were stored under
  the videogram name, and `read_columns` warns when the old name is used on such a folder.

All of this is used together in [avsegmenter](https://github.com/fourMs/avsegmenter), which turns a
concert or lecture recording into parts, pieces, speaker turns and a web player with an advanced
research view, plus EBUCore / IIIF / PREMIS / METS metadata for deposit.

Next: [Working with ambiscape](14-‐-Working-with-ambiscape) for what the audio side of the
same recording gives, and `musiscape` for cutting a concert into pieces.
