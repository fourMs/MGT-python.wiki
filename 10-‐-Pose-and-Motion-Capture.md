A pixel measure can say that something moved; a skeleton can say that the left arm
did. Pose estimation finds the body's joints in ordinary video—head, shoulders,
elbows, down to the feet—and tracks where each one goes, and marker-based motion
capture measures the same thing with reflective markers and specialised cameras, far
more precisely. This page covers both: drawing skeletons and their trajectories, and
reading the numbers behind them.

Three sources of pose and motion-capture data feeding the downstream signal analysis on the other Sound–Motion Analysis Toolkit pages: rendered skeleton video and plots via `MgVideo.pose()` and friends, markerless landmark trajectories via `_posetools`, and marker-based motion capture I/O via `_mocap`. The rendering methods return `MgVideo`, `MgFigure` or `MgImage` objects for visualization. `_posetools` and `_mocap` hand back plain numpy trajectory arrays instead.

---

## Pose rendering (`MgVideo.pose()`)

> **Backend availability depends on your OpenCV.** The OpenPose backends
> (`body_25`, `coco`, `mpi`) are Caffe models, and OpenCV removed its Caffe
> importer in 5.0—on OpenCV 5 they cannot run at all, and `pose()` raises a
> `MgDependencyError` saying so rather than failing deep in the run. MediaPipe
> is unaffected: it carries its own weights and never touches `cv2.dnn`. If you
> need the OpenPose skeletons, `pip install 'opencv-python<5'`. See
> [Installation](0-‐-Installation).
>
> **A caution on what MediaPipe reports.** It always emits 33 landmarks, and
> the visibility column is not a statement about whether a body part is in
> frame. On a close-up of a hand it will return a full skeleton, legs included,
> at high confidence. Do not use landmark visibility to decide how much of a
> body the camera can see; it does not answer that question.


All pose-rendering methods are called on an `MgVideo` object and return a result you can display or chain into further methods (for the complete `MgVideo` method index see [Video Analysis](4-‐-Video‐based-Processes)).

- `pose()`—skeleton estimation; MediaPipe (default; fast on plain CPU, 33 landmarks) or OpenPose (multi-person); optional per-marker motion trails (`marker_history`) (returns `MgVideo`)
- `pose_waterfall()`—3D spatio-temporal waterfall of pose markers in `(x, time, y)` space; `style='trajectories'` (default, continuous per-marker paths), `'markers'`, `'skeleton'`, or `'both'` (markers/skeleton at sampled time slices); `axes=False` for a clean render, `crop=True` to tighten to the data and trim whitespace; a pose-based counterpart to `silhouette_waterfall()` (returns `MgFigure`)
- `pose_segments()`—circular (polar rose) motion plots + circular statistics (mean angle, resultant length R, circular std, range of motion, mean angular speed) for each body segment (the bone between two joints); saves a stats CSV. Reuses cached pose keypoints from a prior `pose()` call, otherwise runs `pose()` first (returns `MgFigure`)
- `pose_center()`—centre the pose data on its global centroid (a 2D port of the MoCap Toolbox `mccenter`) (returns `MgFigure`)
- `pose_distance()`—per-marker cumulative distance travelled plus the average across markers (a 2D port of the MoCap Toolbox `mccumdist`) (returns `MgFigure`)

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

---

## Landmark-trajectory extraction (`_posetools`)

The array-level counterpart to the rendering-oriented `MgVideo.pose()` pipeline above: use this module for plain numpy trajectories to feed into QoM/alignment/event-detection, rather than a rendered skeleton video.

- `extract_pose_landmarks(filename, fps=None, width=None, model_complexity=1, world_landmarks=False, min_detection_confidence=0.5, min_tracking_confidence=0.5, max_frames=None, target_name=None, quiet=True, verbose=True)`—runs MediaPipe Pose over a whole video via an FFmpeg decode pipe and returns tidy per-landmark trajectories (33 MediaPipe landmarks). Needs the optional `mediapipe` dependency (`pip install musicalgestures[pose]`), imported lazily. Returns a dict with `time`, `landmarks` (F, 33, 3) = (x_px, y_px, visibility), optional `world`, `detected`, `detection_rate`, `fps`, `width`, `height`, `names`; pass `target_name` to also write a tidy CSV.
- `midpoint(a, b)`—element-wise midpoint of two landmark trajectories, e.g. the shoulder midpoint as an upper-torso proxy point.

For pose-derived quantity-of-motion metrics (`pose_qom()`, `body_scale()`, `normalized_qom()`), see the Quantity of motion section of the [Motion, Audio and Posturography Toolkit](13-‐-Motion,-Audio-and-Posturography-Toolkit) page.

## Pose-derived signals (limb speed, impacts)

- `limb_speed_from_landmarks(xy, confidence, fps, conf_gate=0.5, merge='max_lr', smooth_taps=3)`—confidence-gated image-plane speed of one or more candidate limbs (e.g. left/right wrist), merged by element-wise maximum so motion of *either* limb registers. Numpy-only—works with landmarks from MediaPipe, OpenPose, YOLO-pose or mocap.
- `impact_events(pos_by_point, fps, rel_thresh=0.12, min_interval_s=0.10)`—candidate impact events from point trajectories via double-differentiated (acceleration) peaks, bilateral max across candidate points. Returns `{"index", "time", "magnitude", "accel"}`.

### Quick example

```python
# Markerless video pose: extract landmarks, then derive limb speed and impacts
result = mg.extract_pose_landmarks('/path/to/video.mp4', fps=25, width=480)
wrists = result['landmarks'][:, [15, 16], :2]           # left/right wrist xy
conf = result['landmarks'][:, [15, 16], 2]               # visibility
speed = mg.limb_speed_from_landmarks(wrists, conf, fps=result['fps'])
impacts = mg.impact_events(wrists, fps=result['fps'])
```

---

## Pose timeline (`MgVideo.pose_timeline()`)

Postures and trajectories over time, flat enough to read at a glance—three views of one
pose pipeline behind one function.

- **`view='strip'`**—postures at regular instants, each centred and scaled so two are
  comparable even when the dancer stood at different distances. `trajectories='traces'`
  gives every landmark a fading history behind its own posture; `'spatial'` threads head,
  pelvis and feet through the postures instead.
- **`view='room'`**—skeletons where they actually stood, with the route drawn over them.
  Worth reaching for only when the subject travels; on a recording made on one spot the
  skeletons pile up and `strip` is the view that reads.
- **`view='bands'`**—one row per body region carrying its joint angles, so a held
  posture is a flat band—which `posegram` cannot show, since it carries landmark
  *speed* and a held limb has none. Frames the detector missed stay white: gaps are shown,
  not interpolated.

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_pose_timeline_strip.png" alt="pose_timeline strip view of the bundled dancer example">

*The bundled `dancer.avi` as a strip: twelve postures, one glance.*

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_pose_timeline_bands.png" alt="pose_timeline bands view of the bundled dancer example">

*The same recording as bands: the arm and hand rows carry the dance, the legs hold still,
and the white columns are frames the detector missed.*

### Quick example

```python
video = mg.MgVideo('session.mp4')
video.pose_timeline(view='strip', trajectories='traces')   # -> MgFigure
video.pose_timeline(view='bands')
```

## Mocap I/O (`micromotion.mocap`, re-exported as `musicalgestures._mocap`)

These three live in [micromotion](https://github.com/fourMs/micromotion) and are re-exported here, so their signatures and return values are documented once, at <https://fourms.github.io/micromotion/>. New code should import from `micromotion` directly.

- `read_qtm_tsv()`—robust reader for Qualisys Track Manager (QTM) TSV exports: locates the `MARKER_NAMES` header, autodetects the numeric data block, converts exact-zero XYZ gap-fills to `NaN`, falls back from UTF-8 to latin-1. Returns `(marker_names, data, fs)` with `data` of shape `(T, M, 3)`.
- `compare_modality_envelopes()`—resample two precomputed motion envelopes onto a common one-second grid and correlate them, for example to validate a video-pose QoM envelope against a mocap QoM envelope. Returns `{"r", "n"}`.
- `dominant_frequency()`—dominant Welch spectral peak of a signal within a band, for example a body-part speed or vertical-position signal. This one is not re-exported at the top level, because it would shadow `musicalgestures.dominant_frequency` from `_analysis`, which takes a different signature. Call it as `musicalgestures._mocap.dominant_frequency(...)` or from `micromotion.mocap`.

### Quick example

```python
names, data, fs = mg.read_qtm_tsv('/path/to/session.tsv')   # data: (T, M, 3)
agreement = mg.compare_modality_envelopes(mocap_env, video_env, fs_a=fs, fs_b=30.0)
```

## Provenance

The pose-rendering `MgVideo` methods (`pose()`, `pose_waterfall()`, `pose_segments()`) are core toolbox features, not tied to a specific study; `pose_center()` and `pose_distance()` are 2D ports of the MoCap Toolbox's `mccenter`/`mccumdist`.

The mocap I/O and `_posetools` come from the *still standing* and Westney-comparisons studies (Jensenius). `read_qtm_tsv()` is a single robust QTM loader for the formats those studies used, and `compare_modality_envelopes()` is the MediaPipe-versus-mocap validation from the *still standing* study; both live in micromotion. `_posetools` covers the studies' landmark extraction plus the cymbal-comparison study's markerless striking-wrist speed and kinematic impact detection. That last pair follows the paper's method description, and its numeric defaults are that study's provisional values for 120 Hz mocap hand data, to be tuned per dataset.

## API docs

- [`_posetools` API reference](https://fourms.github.io/MGT-python/musicalgestures/_posetools/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_posetools.py)
- [micromotion documentation](https://fourms.github.io/micromotion/)—the reference for the mocap I/O functions
- [Video Analysis](https://fourms.github.io/MGT-python/user-guide/video-analysis/) on the docs site—full `MgVideo` reference, including `pose()` and related rendering methods
