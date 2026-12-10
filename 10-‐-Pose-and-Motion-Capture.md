A pixel measure can say that something moved, and a skeleton can say that the left arm
did. Pose estimation finds the body's joints in ordinary video—head, shoulders,
elbows, down to the feet—and tracks where they go. Marker-based motion
capture measures the same thing with reflective markers and specialised cameras, far
more precisely. The toolbox draws skeletons and their trajectories from both, and
returns the numbers behind them.

Prerequisites: [02 Loading and showing videos](02-‐-Loading-and-showing-videos) and [04 Video-based Processes](04-‐-Video‐based-Processes). Position, posture and pose are defined on [Concepts](https://fourms.github.io/MGT-python/concepts/#two-rows-three-levels).

Skeleton video and plots come from `MgVideo.pose()` and its relatives, plain numpy
trajectories from `extract_pose_landmarks()`, and marker-based recordings from the mocap
readers. The trajectories feed the measures in
[Sound–Movement Analysis Toolkit](13-‐-Sound–Movement-Analysis-Toolkit).

Pose estimation returns position, which is where each landmark sits in the image, frame by frame. A landmark is one tracked point on the body, such as a wrist or a knee. Function and parameter names also call these points keypoints (`keypoint_trajectories()`) and markers (`marker_history`), after the reflective markers of motion capture. A posture is a configuration the body holds for a while, and a pose is a posture that carries meaning, which the toolbox only ever proposes as a label. The [Concepts page](https://fourms.github.io/MGT-python/concepts/) on the docs site lays out the full scheme, and the [posture segmentation section](#segmenting-postures-_postures) puts it to work.

## Installing a pose backend

The default pose backend (MediaPipe) is an optional dependency:

```bash
pip install musicalgestures[pose]
```

This pulls in `mediapipe>=0.10`, which works with either of MediaPipe's API families and
downloads its model (8–28 MB, by `model_complexity`) on first use. `extract_pose_landmarks()`
needs MediaPipe. `MgVideo.pose()` without MediaPipe falls back to the OpenPose `body_25`
backend, which needs OpenCV 4. [Pose estimation](https://fourms.github.io/MGT-python/installation/#pose-estimation) on the documentation site says which
backends run on which OpenCV.

MediaPipe (Lugaresi et al., 2019) is fast on plain CPU, tracks one person, and returns the 33 landmarks of BlazePose (Bazarevsky et al., 2020) with depth and visibility estimates. The OpenPose variants (Cao et al., 2021) are slower but handle multiple people in frame.

## Pose rendering (`MgVideo.pose()`)

> **A caution on what MediaPipe reports.** It always emits 33 landmarks, and
> the visibility column is not a statement about whether a body part is in
> frame. On a close-up of a hand it will return a full skeleton, legs included,
> at high confidence. Landmark visibility does not tell how much of a body the
> camera can see.

The rendering methods are called on an `MgVideo`. [Pose Tracking](https://fourms.github.io/MGT-python/user-guide/pose-tracking/)
on the documentation site lists their parameters.

- `pose()`: the skeleton video, from MediaPipe (one person, 33 landmarks) or OpenPose (several people), with optional motion trails (`marker_history`).
- `pose_waterfall()`: the markers in `(x, time, y)` space, as continuous paths (`style='trajectories'`) or sampled skeletons, the pose counterpart to `silhouette_waterfall()`.
- `pose_segments()`: a polar rose and circular statistics (mean angle, resultant length, range of motion) for each body segment, the bone between two joints.
- `pose_center()` and `pose_distance()`: the pose centred on its global centroid, and each marker's cumulative distance, 2D ports of the MoCap Toolbox's `mccenter` and `mccumdist` (Burger & Toiviainen, 2013).

![Pose waterfall (trajectories)](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pose_waterfall_trajectories.png)

![Pose waterfall (skeleton)](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pose_waterfall_skeleton.png)

![Pose segments circular statistics](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pose_segments.png)

### Quick example

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')

mv.pose().show()                                       # skeleton video (MediaPipe by default)
mv.pose_waterfall(style='trajectories').show()         # 3D spatio-temporal waterfall
mv.pose_waterfall(style='skeleton', crop=True).show()  # sampled skeleton slices, cropped
mv.pose_segments(n_bins=24, cmap='magma', ncols=4).show()  # per-segment circular statistics
mv.pose_center().show()                                # centre pose data on global centroid
mv.pose_distance().show()                               # per-marker cumulative distance
```

![Pose centre of the dancer: the markers' paths centred on the global centroid, coloured by marker](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pose_center.png)

*`pose_center()`: every marker's path relative to the body's centroid.*

![Pose distance of the dancer: each marker's cumulative distance over time, and the total per marker ranked](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pose_distance.png)

*`pose_distance()`: the distance each marker has travelled, over time and in total.*

### Styling the render

The skeleton video has several styles, and the summary images are on by default:

```python
mv.pose(style='markers', overlay=False)          # keypoints only, no video underneath
mv.pose(style='skeleton')                        # joint lines only
mv.pose(overlay=False, background='white')       # print-friendly, black skeleton on white
mv.pose(marker_history=10)                       # fading motion trail per marker
mv.pose(data_format=['csv', 'c3d'])              # also write a .c3d mocap file
```

`model` picks the backend, `device='gpu'` the inference delegate (falling back to the CPU),
and `threshold` the confidence below which a keypoint is discarded. An average-pose image and a
marker-trajectories image, each with a stats CSV, are saved by default.

Inference is the slow part, and it runs once. With `use_cache=True` (the default), a second `pose()` call with the same `model` and `threshold` reuses the already-computed keypoints, so a different `style`, `overlay` or `background` renders near-instantly:

```python
mv.pose(style='markers')      # runs inference, caches keypoints
mv.pose(style='skeleton')     # reuses cache: near-instant, no re-inference
```

## Landmark-trajectory extraction (`_posetools`)

For numbers without a rendered video, `extract_pose_landmarks()` decodes the video through an FFmpeg raw-video pipe (optionally resampled and resized first), runs MediaPipe Pose per frame, and returns tidy numpy trajectories, with no video output involved.

```python
from musicalgestures import extract_pose_landmarks

traj = extract_pose_landmarks(
    'strike.mp4',
    fps=30,                # resample to 30 fps before inference (None = native)
    width=640,             # resize analysis frames to 640 px wide (None = native)
    model_complexity=1,    # 0=lite, 1=full, 2=heavy
    world_landmarks=False, # set True to also collect 3D world landmarks (metres)
    target_name='strike_pose.csv',   # optional: also write a tidy CSV
)

traj['landmarks']        # (F, 33, 3) — per-frame (x_px, y_px, visibility)
traj['detected']         # (F,) bool — per-frame detection flag
traj['detection_rate']   # fraction of frames with a detected pose
traj['fps'], traj['width'], traj['height']
traj['names']            # the 33 MediaPipe landmark names, row order of the landmark axis
```

![extract_pose_landmarks on dancer.avi: MediaPipe landmark dots overlaid on each frame (wrists highlighted), with the wrist-speed signal from limb_speed_from_landmarks growing below](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/pose_landmarks.gif)

A frame where MediaPipe finds no pose is a row of `NaN` in `traj['landmarks']` (and `traj['world']`), never zeros or a dropped row, so all frames keep their timestamps in `traj['time']`. The derived-signal functions carry these gaps through and do not read them as stillness.

With `verbose=True` (the default), a call prints a one-line summary:

```
strike.mp4: 900 frames at 30 fps (640x360), pose detected in 97% of frames.
```

`traj['detection_rate']` holds the same number, for flagging poor takes before further analysis. Only `extract_pose_landmarks()` needs MediaPipe. The numpy-only functions in the next sections work without it.

`midpoint(a, b)` is the element-wise midpoint of two landmark trajectories, typically the shoulder midpoint (landmarks 11/12) as an upper-torso proxy point. NaNs propagate, so the midpoint is NaN wherever either input is NaN.

```python
from musicalgestures import midpoint

shoulders = midpoint(traj['landmarks'][:, 11, :2], traj['landmarks'][:, 12, :2])  # (F, 2)
```

For pose-derived quantity-of-motion metrics (`pose_qom()`, `body_scale()`, `normalized_qom()`), see the Quantity of motion section of the [Sound–Movement Analysis Toolkit](13-‐-Sound–Movement-Analysis-Toolkit) page.

## Pose-derived signals (limb speed, impacts)

Two numpy-only functions turn landmark trajectories into motion signals and events. The trajectories can come from `extract_pose_landmarks()`, `MgVideo.pose()`'s saved CSV, or any other source such as OpenPose, YOLO-pose (Maji et al., 2022) or motion capture.

### Limb speed

`limb_speed_from_landmarks(xy, confidence, fps, conf_gate=0.5, merge='max_lr', smooth_taps=3)` computes the confidence-gated image-plane speed of one or more candidate limbs:

```python
from musicalgestures import limb_speed_from_landmarks

wrists = traj['landmarks'][:, [15, 16], :2]   # left/right wrist, px
conf = traj['landmarks'][:, [15, 16], 2]      # MediaPipe visibility

speed = limb_speed_from_landmarks(wrists, conf, traj['fps'], conf_gate=0.5, merge='max_lr')
# speed: (F,) px/s — bilateral max of left/right wrist speed, lightly smoothed
```

Frames whose landmark confidence falls below `conf_gate` are masked to NaN before differentiation. The per-limb speed is the central-difference magnitude of the pixel path, in px/s. Candidate limbs are merged by element-wise maximum (`merge='max_lr'`) so motion of *either* limb registers, and the result is lightly smoothed with a short NaN-aware moving average (`smooth_taps=3` by default).

> **Speed precedes contact.** A limb-speed peak marks the moment of maximum
> downstroke speed, not the moment of contact or arrest. A striking limb
> decelerates sharply at impact, so the speed peak—and any peak-picker run on
> this signal—occurs slightly before the contact event that an audio onset or
> an acceleration peak would register. Account for this bias when comparing
> event times against other data types. This is also a single-camera 2D signal.
> Motion towards or away from the lens is foreshortened, so pixel speed is not
> metric speed.

The function does not pick peaks on the returned signal. The general adaptive peak-picker `pick_peaks` (`_peaks` module, covered on the [Sound–Movement Analysis Toolkit](13-‐-Sound–Movement-Analysis-Toolkit) page) is a good default.

![The dancer's wrist speed, and the candidate impacts found at peaks of wrist acceleration](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_limb_speed_impacts.png)

### Impact events

`impact_events(pos_by_point, fps, rel_thresh=0.12, min_interval_s=0.10)` finds candidate impacts from acceleration peaks:

```python
from musicalgestures import impact_events

impacts = impact_events(wrists, traj['fps'], rel_thresh=0.12, min_interval_s=0.10)
impacts['time']        # impact times (s)
impacts['magnitude']   # merged acceleration magnitude at each impact
impacts['accel']       # the full merged acceleration-magnitude signal, for plotting
```

The candidate points (e.g. the two wrist landmarks) are double-differentiated to acceleration by central differences, merged by element-wise maximum across points, and peak-picked with a relative threshold (`rel_thresh` × the signal's max) and a minimum inter-impact interval (`min_interval_s`). Double-differentiation is noisy and also responds to the backswing, not only the collision. Treat the results as *candidate* impacts and validate them against another data type where possible, for example audio onsets or the mocap comparison further down. For whole-image visual impact detection from video with no landmarks at all, use `MgVideo.impacts()`.

## Pose timeline (`MgVideo.pose_timeline()`)

`pose_timeline()` draws postures and trajectories over time in a flat figure. One function
gives four views of one pose pipeline.

- **`view='strip'`**: postures at regular instants, each centred and scaled so two are
  comparable even when the dancer stood at different distances. `trajectories='temporal'`
  gives the landmarks a fading history behind their own posture; `'spatial'` threads head,
  pelvis and feet through the postures, and the two are often asked for together.
- **`view='room'`**: skeletons where they stood, with the route drawn over them and
  a dot where each drawn posture stands. The moments are chosen for spatial separation, as in
  `multishot`, since evenly spaced ones land on top of each other. The view suits a dancer who
  travels. On a recording made on one spot the skeletons pile up, and `strip` reads better.
- **`view='bands'`**: one row per body region carrying its joint angles, so a held
  posture is a flat band, which `posegram` cannot show, since it carries landmark
  *speed* and a held limb has none. Dark is folded and bright extended, and the rows read
  down the body, head, torso, arms, hands, legs, in the order `posegram` uses, so the two can
  be read row for row. Frames the detector missed stay white, so gaps are shown and not
  interpolated.

- **`view='marey'`**: every posture as thin light lines with dots at the joints on black,
  at its true size and place, each moved `step` pixels to the right of the one before.
  Postures overlap, time runs left to right, and the picture is brightest where the body
  dwelt. It follows Étienne-Jules Marey's chronophotographs on a fixed plate, which show a
  figure in a black suit with white stripes as a train of overlapping line figures.

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_pose_timeline_strip.png" alt="pose_timeline strip view of the bundled dancer example">

*The bundled `dancer.avi` as a strip: twelve postures, one glance.*

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_pose_timeline_bands.png" alt="pose_timeline bands view of the bundled dancer example">

*The same recording as bands: the arm and hand rows carry the dance, the legs hold still,
and the white columns are frames the detector missed.*

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_pose_timeline_marey.png" alt="pose_timeline marey view of the bundled dancer example">

*The first 20 seconds as a Marey strip: 500 postures at 3 pixels apart.*

The `marey` view works for a few seconds and for a whole recording. `step` is the shift per
posture in output pixels, and `every` draws every n-th frame. A short phrase can be drawn
frame by frame. With `every=15`, a quarter of an hour at 30 frames a second gives about 1,800
postures and a strip 5,400 pixels wide. A strip wider than 32,000 pixels is refused. With
`held=True` the axis of what the person holds, such as an instrument, is found in the drawn
frames and drawn in a second colour. `segments` takes a ready-made `(frames, 4)` array of lines. The view needs pixel landmarks from a fixed camera, and it leaves out a posture the
detector missed while keeping its place in time. The assumptions behind `held` are listed
under Silhouette panels on [Video-based Processes](04-‐-Video‐based-Processes).

With `audio=True` the video's own sound is drawn under the strip, mirrored like a waveform
and on the strip's clock, so a phrase's notes and rests line up with the postures above them.
`peak_envelope()` gives the level it draws (the largest sample in short windows, so attacks
survive). Passing other `(times, levels)` to `pose_timeline` draws another recording, such as
an external microphone, in the same lane.

Where `strip` picks a dozen postures and normalises each, `marey` draws them all and
normalises none, so it shows the motion between the moments and keeps a step to the side as
a step to the side.

### Reading the trajectories on the strip

The temporal traces are usually the most informative. The fade shows the order, while a history
at constant opacity says a limb was in several places without saying which it reached last.
The traces also keep density local to each figure, so a busy passage reads as a busy figure.
A single line through a fast section becomes a scribble across the whole strip.

The spatial lines follow averaged groups in room space. Head, pelvis and feet together carry
what a body does vertically, and an average of several landmarks is steadier than any one. In
the strip's body space the pelvis is the origin by construction, since the postures are
centred on it, so following it there would draw a straight line whatever the dancer did.

The spatial lines are smoothed harder than the traces, 45 frames against 9, because they
carry carriage and not gesture. That works where the body has a stable carriage, as in
standing, walking and slow phrases. In floor work the head and pelvis swing through large arcs
many times, and a filter wide enough to calm the lines there removes the arcs everywhere. Use
the temporal traces for fast passages.

The room route, `'path'`, is a schematic and is drawn as one. Normalising the postures
removed their translation, so the route cannot be to scale in that space.

The skeletons are black and not coloured by time, since a ramp across the strip repeats
what the left-to-right order already says and costs contrast at the pale end. The only text
is the time axis and its unit, `time (s)` with a time base and `time (frames)` without,
because 175 is a different claim in each. Everything else belongs in the caption of whatever
the figure goes into.

### Limits of the timeline

The timeline is downstream of the pose detector, which on a dance corpus finds a body in 99
to 100% of frames, including a dark costume against a black curtain. What it loses is
individual landmarks, the wrists most often, and a row that needs one is a gap wherever it is
missing. It assumes a performer who moves. On a seated musician the postures are nearly
identical, and the strip says little that a single frame would not.

The `posegram` is the timeline's complement. `MgVideo.posegram()` puts one landmark per row, ordered head to foot and coloured by that landmark's speed. It answers the question a motiongram answers for pixels, such as what was moving at 04:12. `posegram_spatial()` puts image position on the vertical axis and time across, so it can be laid directly beside a y-motiongram, or, with `axis='horizontal'`, beside an x-motiongram turned on its side ([Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names)). See the [`_posegram` API reference](https://fourms.github.io/MGT-python/musicalgestures/_posegram/).

![The dancer's posegram: landmark speed with one row per landmark, grouped as head, torso, arms, hands and legs](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_posegram.png)

*`posegram()` on the bundled `dancer.avi`: the arms and hands carry the motion.*

### Quick example

```python
video = mg.MgVideo('session.mp4')
video.pose_timeline(view='strip', trajectories='temporal') # -> MgFigure
video.pose_timeline(view='bands')
video.pose_timeline(view='marey', every=15, held=True)     # every posture, with the instrument
video.posegram()                                           # landmark speed, head to foot
```

## Keypoint trajectories (`keypoint_trajectories()`)

Where did the hands go during a phrase, and in which order? The trajectory render of
`pose()` draws every marker over the whole video in one colour per marker, so a hand that
goes out and comes back reads as one line. `keypoint_trajectories()` is for a few chosen
points. The paths are drawn over a still of the scene and coloured by time on one shared
scale. Beside it are the point's horizontal and vertical positions over time, relative to
its median.

```python
mv = mg.MgVideo('pianist.avi')
mv.pose()                                   # once; the keypoints are cached
mv.keypoint_trajectories(markers=['nose', {'hands': ['left_wrist', 'right_wrist']}])
```

A marker is a keypoint name, an index, the mean of a group of keypoints, or an extra
track on the same frames, such as the tip of an instrument from `track_rod_tip()`. A name
that does not exist raises an error and does not leave a missing line.

![Paths of the dancer's wrists and ankles from 25 to 40 s over the empty room, coloured by time, with their positions over time](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_keypoint_trajectories.png)

## The tip of an instrument (`track_rod_tip()`)

A pose model finds the hand that holds a bow, a stick or a trombone slide, not the thing
itself, and the hand keypoint jitters, by as much as the distance between two slide
positions within one held note. `track_rod_tip()` finds the far
end of a thin rigid part in the pixels, in three steps:

1. a rolling median of frames sampled around each frame removes the static scene (a
   player who keeps moving disappears from it, and so does what they hold);
2. the foreground is thresholded and its broad parts (the body, a page turned on a stand)
   are removed, so a line a few pixels wide remains;
3. rays are cast from an anchor keypoint (the mouth for a trombone, the hand for a bow)
   around a hint direction (the hand), and the longest thin stretch that starts near the
   anchor ends at the tip.

```python
from musicalgestures import track_rod_tip
res = track_rod_tip('take.mp4', anchor=mouth_xy, times=pose_t, anchor_size=(1280, 720),
                    hint=hand_xy, windows=[(60, 90)], hwaccel='cuda')
```

It runs at the video's own frame rate (a slide moves between positions in about a tenth
of a second), and returns the tip and the anchor-to-tip length in pixels per frame. What a
length means depends on the caller's calibration. For a trombone, that is the lengths of notes
whose pitch fixes the slide position. A tip hidden behind something in front of the rod is
reported where the visible rod ends, which is too short. The anchor's jitter also enters
the length, so smooth a pose anchor first.

## Mocapgrams from pose (`pose_mocapgram()`)

A mocapgram (Jensenius et al., 2009) is to motion capture what a motiongram is to video: one row per marker, time along,
and the marker's place as colour. `pose_mocapgram()` makes one from pose keypoints, through
micromotion's `mocapgram`. It draws x, y and z as red, green and blue about each keypoint's own
centre, so grey is a point at rest and a colour is a direction. A second variant suits a single
camera, which sees the image plane better than depth. Depth becomes brightness, and the direction
of the point from the body's centre in the image becomes its hue (`hue_key()` draws the key).
MediaPipe's world landmarks are centred on the hips, so the hips stay grey in both, and their
depth is an estimate from one camera, not a measurement.

![Mocapgrams of 13 of the dancer's keypoints, one row each, in the rgb and the depth variant, with the hue key](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_pose_mocapgram.png)

## Height and speed of body parts (`marker_heights()`, `marker_velocity()`)

How high does a player hold the hands, and how fast does the slide hand move? `marker_heights()`
gives each chosen part's height above the hips in torso lengths, with up as up, and
`marker_velocity()` its speed and left-right velocity in torso lengths per second, band-limited
0.2 to 5 Hz through micromotion. Parts that are often hidden (the far knee, feet below the
frame) get their own visibility gate, and a hidden stretch stays a gap. Pass `frame=(width, height)` as
well. A pose model places points it cannot see, such as feet below the frame, with a fair
confidence, and the frame bounds turn those points into gaps.

![Height above the hips and speed of the dancer's hands, head and knees, in torso lengths](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_marker_heights.png)

## Sway modes (`pose_modes()`)

How does a player sway, and does it follow the music? A principal component analysis of
head, shoulders, hips and a still reference (knees or ankles) separates the shared ways
the body moves into modes. A mode has loadings (how much each point moves in it), a
time series and a dominant period. Two descriptors help to name a mode.
`horizontal_share` gives the horizontal part, which in a side view is forward and back.
`translation` is near 1 when all points move the same way, as in a lean or a step, and near 0
when they move against each other, as in a rotation. Two controls keep camera shake from being
read as sway, the still reference's share of each mode and the same analysis on a stretch
where nobody plays.

![The dancer's first three sway modes as arrows on the median posture, and how far into each mode the body is over time](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_pose_modes.png)

## Action functions (`function_spans()`)

The taxonomy of music-related body motion (Jensenius et al., 2010)
has four functions, from the closest to the loosest link to the sound:

- sound-producing: excitation (striking, bowing, blowing) and modification (fingering, a
  trombone slide);
- sound-facilitating: support, phrasing and entrainment (a pianist's arm, breathing, a
  foot keeping time);
- sound-accompanying: following or tracing the sound (a hand rising with the pitch, air
  guitar, dancing);
- communicative: meaning or instructions for others (a cue, a nod, a bow).

The categories overlap, and a function is an interpretation. The toolbox turns per-frame
labels into spans and shares (`function_spans`, `function_summary`). The rules that decide
the labels from the sound and the motion depend on the instrument. The analysis that uses them
writes them, with their limits.

![Spans in which the dancer's arms and legs move faster than their 60th percentile, labelled sound-accompanying](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_function_spans.png)

## Segmenting postures (`_postures`)

A dancer who walks across the stage in a held T-shape is holding one posture the whole way. The position changes, and the configuration does not. The `_postures` module cuts landmark trajectories into such held configurations, and it keeps segmentation apart from recognition. A posture is a span where the body's configuration holds still. A pose, a posture that means something, is only ever proposed as a label. The [Concepts page](https://fourms.github.io/MGT-python/concepts/) carries the full position/posture/pose scheme.

- `segment_postures(landmarks, fs, stability=0.1, min_duration=1.0, min_gap=0.25)`: cuts `(frames, 33, 3)` trajectories into `Posture` spans. Configurations are pelvis-centred and torso-scaled first, so the judgement is body-relative on both sides, and stationarity is judged on the fastest-moving landmark region. Frames the detector missed are unknown, not held, and they never extend a posture. A recording in which the body never stops holds no postures, which is the correct answer for continuous motion.
- `key_postures(postures, radius=0.2)`: groups recurring postures by configuration distance, without deciding in advance which postures exist. Returns the groups sorted by total time held, longest first.
- `average_posture(landmarks)`: the per-landmark median configuration of a whole recording, body-normalised.
- `match_postures(postures, template, name)`: labels the postures whose configuration sits within `radius` of a template configuration, so a pose is defined by showing one. Postures that do not match stay as they were.

The normalisation underneath, `normalise_poses()`, is detector-agnostic. It recognises the skeleton topology by landmark count, so MediaPipe's 33 landmarks, YOLO's COCO-17 and the OpenPose skeletons all work unchanged, and an unknown skeleton can pass its own `anchors`.

![The dancer's one recurring held posture and the two times it was held, over the heights of the wrists](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_postures.png)

### Quick example

```python
from musicalgestures._postures import key_postures

video = mg.MgVideo('dance.mp4')
postures = video.postures_from_pose()      # reuses cached pose() landmarks when present
for p in postures:
    print(p)                               # <Posture 12.40-15.10s (landmarks)>

groups = key_postures(postures, radius=0.2)
print(f"{len(groups)} recurring postures, "
      f"the most-held one for {groups[0]['total_duration']:.1f} s in total")
```

A `Posture` carries `start`, `end`, `duration`, a body-normalised `configuration`, a `labels` dict for recognisers to write into, and a `features` dict that `describe_postures()` fills with shape numbers (`spread`, `width`, `height`, all in torso lengths). Empty `labels` is the normal state: most postures are never named.

## The shape of the body (`body_shape()`)

`body_shape()` measures the shape of the upper body in every frame: how far the elbows and wrists reach from the middle of the shoulders (`arm_extent`), the height of each hand above its shoulder, the distance between the hands, where the head is against the shoulders, the tilt of the trunk and of the shoulder line, and how unlike the two arms are (`arm_asymmetry`, 0 when one mirrors the other). Lengths are in shoulder widths, the median over the recording, so a near and a far camera give the same values. Only the upper body is used, so a seated musician is measured like a standing one.

```python
from musicalgestures._posetools import extract_pose_landmarks
pose = extract_pose_landmarks("dancer.avi", model_complexity=2)
shape = mg.body_shape(pose)
facing = shape[shape.shoulder_width > 0.5]      # leave out frames turned away from the camera
```

![body_shape() on dancer.avi: four frames with the upper-body skeleton, at the widest arms, the narrowest arms, the most asymmetric arms and both hands highest, above curves of arm extent and hand spread, the height of each hand, arm asymmetry, and shoulder and trunk tilt, with grey bands where the dancer is turned away](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_body_shape.png)

*`body_shape()` on `dancer.avi`. Grey bands mark frames where the shoulder line is foreshortened because the dancer has turned away; there the tilts and the left-right measures are less reliable.*

Where `_effort` describes how a body moves, `body_shape()` describes the postures it moves through. Both stay on the lower rungs of the ladder in [Levels of description](#levels-of-description): an open, raised posture is measured, not read as joy, and a bowed head is not read as sadness.

## Facial expression (`face_expressions()`)

The face carries much of what a performer shows: concentration, effort, enjoyment, a breath before a phrase. `face_expressions()` runs MediaPipe's face landmarker over a video and returns one row per frame with 52 blendshape scores between 0 and 1, the head's yaw, pitch and roll, and a few composites. A blendshape is one facial action measured against the model's neutral face, after Apple's ARKit set: `mouthSmileLeft` is the left corner of the mouth pulled up, `browInnerUp` the inner brows raised, `eyeBlinkRight` the right eyelid closed. The composites average related blendshapes and keep the 0 to 1 scale: `smile`, `brow_raise`, `brow_lower`, `eye_closure`, `eye_squint`, `jaw_open`, `mouth_press`, `lip_pucker`, `mouth_frown` and `cheek_puff`.

These are facial actions, not emotions. A raised brow may be surprise, effort or a habit of the player, and that reading belongs to the researcher, who has the video, the music and the performer's own account. The model's range also differs between faces and cameras, so thresholds are best taken from the recording itself, for instance its top 5%, rather than fixed in advance. Where the face is turned away the row is NaN rather than zero, so that a pianist looking down at the keys does not appear as a stretch without expression.

```python
import musicalgestures as mg
from musicalgestures._hierarchy import Hierarchy

face = mg.face_expressions("closeup.mp4", out="face.csv")
closed = mg.face_segments(face, "eye_closure", threshold=face.eye_closure.quantile(0.95))
mg.timeseries_to_elan(face, "closeup.mp4", "elan/session",
                      ["smile", "brow_raise", "eye_closure", "jaw_open", "head_yaw"],
                      hierarchy=Hierarchy(levels={"eyes closed": closed, "notes": []}),
                      extra_media=["wide.mp4"])
```

`timeseries_to_elan()` writes three files: the `.eaf` with the videos and one tier per level, a CSV of the curves, and ELAN's time-series configuration, which shows the curves in a Time Series Viewer under the video. The spans are proposals to check against the video; the empty `notes` tier is for the annotator. Everything runs on the machine. Expression data of an identifiable person is personal data and is stored and shared as such.

### Blinks, glances and head movements (`face_events()`)

`face_events()` turns the table from `face_expressions()` into events, each with an onset and an end in seconds, and returns a dict from the kind of event to a list of `Action` objects:

```python
table = mg.face_expressions("pianist.avi", crop=(310, 30, 200, 160))
events = mg.face_events(table)
for a in events["head down"]:
    print(a.start, a.end)
```

The kinds are `blink`, `gaze down`, `smile`, `head down`, `head up`, `head left` and `head right`. A blink is a brief closure that opens again. It is found against the blink score's running median over one second, so that a glance down, which lowers the lids for longer, is not counted. Blinks need a close view of the eyes, and a face that is small in the frame gives few or none. A head movement is an excursion of the head's pitch or yaw from its running posture that returns within two seconds. Frames without a face end an event and never start one.

![The pianist's face found in a crop around the head: the smile, brow_raise and eye_closure composites and the head pitch and yaw over time, with grey bands where no face was found, and the face events as spans beneath](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_face_pianist.png)

*`face_expressions()` and `face_events()` on a crop around the head of `pianist.avi`. The scores are NaN, shown as gaps, wherever the pianist looks down and no face is found.*

A face that is small in the frame and moves about can still be read by cropping around the head in every frame, with the position taken from the pose, and enlarging the crop before the face landmarker sees it. `follow` does this:

```python
from musicalgestures._posetools import extract_pose_landmarks
pose = extract_pose_landmarks("dancer.avi", model_complexity=2)
table = mg.face_expressions("dancer.avi", follow=pose)
```
 The head angles can then be checked against the same angles estimated from the pose (the nose against the ears), which do not depend on the face model.

![The dancer's face, from a crop that follows the nose and is enlarged four times: the smile, brow_raise and eye_closure composites, the head pitch and yaw from the face model drawn solid and the same angles from the pose drawn dotted, and the face events underneath](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_face_dancer.png)

*`face_events()` on `dancer.avi`, with the crop following the head. The head movements are found and the two estimates of pitch and yaw follow each other; at this size no blinks are found.*

### Valence and arousal (`affect=True`)

`face_expressions(..., affect=True)` adds two columns, `valence` and `arousal` (-1 to 1), from HSEmotion's `enet_b0_8_va_mtl` model run on the face the landmarker found. It needs the `affect` extra (`pip install 'musicalgestures[affect]'`); the model is downloaded on first use and runs locally.

```python
face = mg.face_expressions("closeup.mp4", affect=True)
face[["time_s", "smile", "valence", "arousal"]]
```

The two columns differ in kind from everything else in the table. The blendshapes say what moved; valence and arousal are what a model, trained on people's judgements of photographs, would say a viewer reads in the face. They sit on the top rung of the ladder below, and a result built on them is a statement about attribution, not about what the performer felt. On a pianist's close-up, valence followed the smile composite closely, which is the expected behaviour and also the limit: much of what the model calls positive is a smile. The model was trained on AffectNet, whose licence covers non-commercial research. Emotion categories (happiness, surprise and so on) are left out on purpose, since several recognisers run on the same musician agreed little on them.

### Levels of description

The terms used for body data form two ladders, one over time and one at an instant, and each rung adds expression and subjectivity:

| Over time | At an instant | What is described | Who decides |
|---|---|---|---|
| motion | position | displacement, and where a point is | the measurement |
| action | posture | a bounded, goal-directed unit, and the configuration of the body | the measurement, with a segmentation |
| gesture | pose | a meaningful unit, and a configuration held to express something | an observer |

The face fits the same ladders. Landmarks, head angles and the motion of the face are motion and position. A blendshape score at one frame is a posture of the face; a blink, a glance down or a smile, with an onset and an end, is an action. Naming a smile as friendliness, or a frame as sadness, is the gesture rung: an interpretation, which an emotion classifier makes on behalf of the people who labelled its training photographs.

The rungs differ in how far methods agree. On a recording of a pianist, eleven pose detectors placed the keypoints within a few pixels of one another, and four emotion recognisers agreed closely on when she smiled, since a smile is a clear action. On every other frame their emotion labels agreed little more than chance, and their "surprise" followed her raised brows: a posture read as a gesture. The names in the field skip rungs in the same way. Pose estimation estimates positions, at most a posture; facial action units are measured as configurations; emotion recognition goes from posture to an attributed inner state without passing through action.

Each output of the toolbox is therefore named for its rung. `face_expressions()` returns postures of the face, and `face_segments()` turns them into actions that can be checked against the video. An emotion label or a valence curve from another model belongs on the gesture rung, as what the face looks like to that model, and is read beside the performer's own account rather than in place of it.

## Mocap I/O (`micromotion.mocap`, re-exported as `musicalgestures._mocap`)

These three come from [micromotion](https://github.com/fourMs/micromotion), where their implementations are documented, at <https://fourms.github.io/micromotion/>. `read_qtm_tsv()` is re-exported as it is, and `compare_envelopes()` calls micromotion's `compare_modality_envelopes()`.

- `read_qtm_tsv()` reads a Qualisys Track Manager TSV export as `(marker_names, data, fs)`, with gap-fill zeros as `NaN`.
- `compare_envelopes()` correlates two motion envelopes on a one-second grid, for example video pose against mocap. `compare_modality_envelopes()` is a deprecated name for it, removed in 2.0.
- `dominant_frequency()` gives the dominant spectral peak in a band. It is not re-exported at the top level, where `musicalgestures.dominant_frequency` is a different function; call it from `micromotion.mocap`.

### Worked example: validating video pose against mocap

When both a video and a synchronised motion-capture recording exist, the two can check each other. The applications and limits of markerless capture measured against marker-based systems are reviewed in Wade et al. (2022). Extract a pose envelope from the video, compute the same envelope from the mocap markers, and correlate:

```python
from musicalgestures import (
    extract_pose_landmarks, pose_qom,
    read_qtm_tsv, group_qom, compare_envelopes,
)

# 1. Video-derived pose envelope
traj = extract_pose_landmarks('take01.mp4', fps=30, width=640)
wrist = traj['landmarks'][:, 16, :2]                      # right wrist, px
qom_video, speed_video, fs_video = pose_qom(wrist, traj['fps'])

# 2. Motion-capture envelope, same body part
marker_names, mocap_data, fs_mocap = read_qtm_tsv('take01.tsv')
i = marker_names.index('RWrist')
speed_mocap, fs_mocap_out = group_qom(mocap_data[:, [i], :], fs_mocap)[1:]

# 3. Compare the two envelopes
result = compare_envelopes(speed_video, speed_mocap, fs_video, fs_mocap_out)
print(f"video vs. mocap agreement: r={result['r']:.2f} over {result['n']} s")
```

`compare_envelopes` takes *precomputed* 1-D envelopes and does not compute quantity of motion itself. It resamples both to a common one-sample-per-second grid. It then returns their Pearson correlation (`r`) and the number of overlapping seconds (`n`). `r` is `NaN` if fewer than 3 s overlap or either envelope is constant. Because the per-second binning uses an integer-rounded step, non-integer frame rates (e.g. 29.97 fps) drift slightly over long signals. Treat this as a validation check, not a precise-alignment tool.

## Provenance

`pose_center()` and `pose_distance()` are 2D ports of the MoCap Toolbox's `mccenter` and
`mccumdist`. The numeric defaults of `limb_speed_from_landmarks()` and `impact_events()` are
provisional values for 120 Hz hand data. Tune them per dataset.

## See also

- [Pose Tracking](https://fourms.github.io/MGT-python/user-guide/pose-tracking/) on the documentation site: parameters and returns for everything in this chapter
- [`_posetools` API reference](https://fourms.github.io/MGT-python/musicalgestures/_posetools/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_posetools.py)
- [`_postures` API reference](https://fourms.github.io/MGT-python/musicalgestures/_postures/): posture segmentation, key postures, template matching
- [micromotion documentation](https://fourms.github.io/micromotion/): the reference for the mocap I/O functions

## References

- Bazarevsky, V., Grishchenko, I., Raveendran, K., Zhu, T., Zhang, F., & Grundmann, M. (2020). BlazePose: On-device Real-time Body Pose tracking. *arXiv*. https://doi.org/10.48550/arXiv.2006.10204
- Burger, B., & Toiviainen, P. (2013). MoCap Toolbox - A Matlab toolbox for computational analysis of movement data. *Proceedings of the Sound and Music Computing Conference*, 172–178. https://jyx.jyu.fi/dspace/handle/123456789/42837
- Cao, Z., Hidalgo, G., Simon, T., Wei, S.-E., & Sheikh, Y. (2021). OpenPose: Realtime Multi-Person 2D Pose Estimation Using Part Affinity Fields. *IEEE Transactions on Pattern Analysis and Machine Intelligence*, 43(1), 172–186. https://doi.org/10.1109/TPAMI.2019.2929257
- Jensenius, A. R., Skogstad, S., Nymoen, K., Godøy, R. I., Torresen, J., & Høvin, M. E. (2009). Reduced displays of multidimensional motion capture data sets of musical performance. *Proceedings of the Conference of the European Society for the Cognitive Sciences of Music*.
- Jensenius, A. R., Wanderley, M. M., Godøy, R. I., & Leman, M. (2010). Musical gestures: Concepts and methods in research. In R. I. Godøy & M. Leman (Eds.), *Musical gestures: Sound, movement, and meaning* (pp. 12–35). Routledge. http://urn.nb.no/URN:NBN:no-62321
- Lugaresi, C., Tang, J., Nash, H., McClanahan, C., Uboweja, E., Hays, M., Zhang, F., Chang, C.-L., Yong, M. G., Lee, J., Chang, W.-T., Hua, W., Georg, M., & Grundmann, M. (2019). MediaPipe: A Framework for Building Perception Pipelines. *arXiv*. https://doi.org/10.48550/arXiv.1906.08172
- Maji, D., Nagori, S., Mathew, M., & Poddar, D. (2022). YOLO-Pose: Enhancing YOLO for Multi Person Pose Estimation Using Object Keypoint Similarity Loss. *arXiv*. https://doi.org/10.48550/arXiv.2204.06806
- Wade, L., Needham, L., McGuigan, P., & Bilzon, J. (2022). Applications and limitations of current markerless motion capture methods for clinical gait biomechanics. *PeerJ*, 10, e12995. https://doi.org/10.7717/peerj.12995
