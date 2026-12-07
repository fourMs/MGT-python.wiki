A concert video can answer two questions that no motion measure can. How many people are
performing? And is the picture moving because the performers move, or because the camera
does? Both answers come from the video alone, and both are cheap to compute once the
recording has been processed.

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes) for quantity of motion and motiongrams ([Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names)), and [10 Pose and Motion Capture](10-‐-Pose-and-Motion-Capture) for pose.

## Who is on stage

```python
import musicalgestures as mg

det = mg.detect_people("concert.mp4", fps=1.0)      # person boxes, once per second (ultralytics extra)
mg.performer_count(det, start_s=378, end_s=668)      # {'estimate': 1, 'median': 1, 'max': 1, 'frames': 290, ...}
```

A person detector finds the audience too: heads and shoulders in the lower part of the
frame, cut off by the bottom edge. Performers stand or sit on a raised stage, so their
heads are in the upper half of the picture. `on_stage` keeps those boxes and drops the
rest. In an ordinary hall, this one geometric fact separates the two well enough. The
detections are plain dicts with normalised box coordinates, so they cache as JSON next to
the recording and any span can be counted later without re-running the detector.

An operated camera rarely shows everyone at once, so a span is summarised by a high
percentile of its per-frame counts (the wide shots), and the median and maximum are
reported beside it so the variation in framing stays visible.

## One mask per person

The motion analyses look at the whole frame. With two dancers, or a performer and an
instrument, they cannot say whose motion they measure. `track_masks` follows each person
with SAM 2 (Segment Anything Model 2) and gives one mask per person per sample. The motion
analyses can then be restricted to one of them.

```python
import musicalgestures as mg

track = mg.track_masks("duo.mp4")                  # people found by YOLO, followed by SAM 2 at 2 fps
mg.mask_holding(track)["longest_clean_s"]          # where each mask can be trusted
m = mg.mask_motion("duo.mp4", track)               # motion inside each mask, 25 fps, beside the whole frame
mg.MgVideo("duo.mp4").motion(mask=track, mask_object=1)   # the usual motion outputs, for person 1 alone
```

Without boxes, people are detected at 20, 40, 60 and 80 s, and the frame with the most
detections prompts SAM 2. Give `boxes` (normalised `x1, y1, x2, y2`) to choose the objects
by hand, for example an instrument. Tracking runs in one-minute chunks, forward and backward
from the prompt frame. With `redetect=True`, each chunk starts from new detections matched
to the carried masks, which keeps a mask from sliding onto the floor or a foot over a long
recording. The track is saved beside the video as `<video>_masks.npz` and read back with
`MaskTrack.load`.

`mask_holding` counts, per person, the samples where the mask is empty (lost), where its
centre jumps, where it shares half its pixels with another mask (merged, where identities
can swap) and where its area has drifted far from the prompt box. It also gives the longest
run without any of them. Dancers apart are held for an hour. Dancers in contact are not, and the
merged share says how much of the recording that affects. Look at the masks drawn over the
video as well before trusting a series.

SAM 2 needs PyTorch with CUDA and is installed from its repository, since it is not on PyPI
under its own name: `pip install huggingface_hub "git+https://github.com/facebookresearch/sam2.git"`.
Detection needs the `yolo` extra. On a laptop GPU the tracking takes about 20 seconds per
minute of video. Check the number of objects it reports against the people present. In a
dark room with stage lights, a detector misses some people or boxes one person twice, and
`boxes` then sets the prompts by hand.

![The dancer's mask on five frames, the motion inside the mask and in the whole frame, and the number of people counted on stage](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_people_masks.png)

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
zoom is a camera move. No consistent geometry together with a large change of the picture
is a cut, and everything else is still. Two things follow:

1. **Motion without the camera.** Mask the seconds where the camera moved or cut before
   summarising quantity of motion, a motiongram or an envelope. Otherwise a pan can become
   the biggest "gesture" in a piece.
2. **Counting per framing.** `performer_count(det, a, b, camera=cam)` changes the unit to a
   *framing*, a still run of at least 10 s. Each framing gets the 75th percentile of
   its counts. The widest framing gives the estimate and the tightest gives the `low` value.

On an IMV concert with a moving camera (14% of the time moving, 25 cuts) the framing rule
was exact for a solo pianist, a guitar-and-bass duo and a five-piece band, where the plain
percentile had counted the audience in the band's wide shot as two more performers. A
17-voice choir came out as 7, since singers occlude each other and no rule about
boxes fixes that. Report this limitation together with the number.

![A clip of the dancer cut to the pianist, with the features matched between frames and the cut detected at 4 s](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/camera_cuts.png)

## Lecture halls

A lecture or a defence differs from a concert in two ways. First, there is no raised stage, so
the audience filter has nothing to key on. Pass `head_below=1.0, cut_head_below=1.0` to switch it
off. Second, the widest framings show the hall and the projected slides, whose figures are not the
speakers, so count the *typical* framing, not the widest.
The call `performer_count(det, a, b, camera=cam, stat="typical")` takes the median over framings. On a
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
- A folder written by an older release may hold the motion means under the videogram name.
  `read_columns` warns when it meets one.

[avsegmenter](https://github.com/fourMs/avsegmenter) combines all of these functions. It turns a
concert or lecture recording into parts, pieces, speaker turns and a web player with an advanced
research view, and adds EBUCore / IIIF / PREMIS / METS metadata for deposit.

## Reference

- [People on Stage and Camera Motion](https://fourms.github.io/MGT-python/user-guide/people-and-camera/) on the documentation site: every call with its parameters
- [Working with ambiscape](14-‐-Working-with-ambiscape): what the audio side of the same recording gives
