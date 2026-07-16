Two complementary data sources for downstream signal analysis (quantity of motion, alignment, event detection, see the other Sound–Motion Analysis pages): marker-based motion capture (`_mocap`) and markerless video pose (`_posetools`). Both hand back plain numpy trajectory arrays rather than rendered output.

---

## Motion capture I/O (`_mocap`)

- `read_qtm_tsv(path)` — robust reader for Qualisys Track Manager (QTM) TSV exports: locates the `MARKER_NAMES` header, autodetects the numeric data block, converts exact-zero XYZ gap-fills to `NaN`, falls back from UTF-8 to latin-1. Returns `(marker_names, data, fs)` with `data` of shape `(T, M, 3)`.
- `compare_modality_envelopes(env_a, env_b, fs_a, fs_b)` — resample two precomputed motion envelopes onto a common one-second grid and correlate them, e.g. to validate a video-pose QoM envelope against a mocap QoM envelope. Returns `{"r", "n"}`.
- `dominant_frequency(x, fs, band=(0.3, 4.0))` — dominant Welch spectral peak of a signal within a band (e.g. a body-part speed or vertical-position signal). **Not re-exported at the top level** (it would shadow `musicalgestures.dominant_frequency` from `_analysis`) — call it as `musicalgestures._mocap.dominant_frequency(...)`.

## Pose landmark trajectories (`_posetools`)

The array-level counterpart to the rendering-oriented `MgVideo.pose()` pipeline (see [Video Analysis](4-‐-Video‐based-Processes)): use this module for plain numpy trajectories to feed into QoM/alignment/event-detection, rather than a rendered skeleton video.

- `extract_pose_landmarks(filename, fps=None, width=None, model_complexity=1, world_landmarks=False, min_detection_confidence=0.5, min_tracking_confidence=0.5, max_frames=None, target_name=None, quiet=True, verbose=True)` — runs MediaPipe Pose over a whole video via an FFmpeg decode pipe and returns tidy per-landmark trajectories (33 MediaPipe landmarks). Needs the optional `mediapipe` dependency (`pip install musicalgestures[pose]`), imported lazily. Returns a dict with `time`, `landmarks` (F, 33, 3) = (x_px, y_px, visibility), optional `world`, `detected`, `detection_rate`, `fps`, `width`, `height`, `names`; pass `target_name` to also write a tidy CSV.
- `midpoint(a, b)` — element-wise midpoint of two landmark trajectories, e.g. the shoulder midpoint as an upper-torso proxy point.
- `limb_speed_from_landmarks(xy, confidence, fps, conf_gate=0.5, merge='max_lr', smooth_taps=3)` — confidence-gated image-plane speed of one or more candidate limbs (e.g. left/right wrist), merged by element-wise maximum so motion of *either* limb registers. Numpy-only — works with landmarks from MediaPipe, OpenPose, YOLO-pose or mocap.
- `impact_events(pos_by_point, fps, rel_thresh=0.12, min_interval_s=0.10)` — candidate impact events from point trajectories via double-differentiated (acceleration) peaks, bilateral max across candidate points. Returns `{"index", "time", "magnitude", "accel"}`.

## Quick example

```python
import musicalgestures as mg

# Motion capture
names, data, fs = mg.read_qtm_tsv('/path/to/session.tsv')   # data: (T, M, 3)
agreement = mg.compare_modality_envelopes(mocap_env, video_env, fs_a=fs, fs_b=30.0)

# Markerless video pose
result = mg.extract_pose_landmarks('/path/to/video.mp4', fps=25, width=480)
wrists = result['landmarks'][:, [15, 16], :2]           # left/right wrist xy
conf = result['landmarks'][:, [15, 16], 2]               # visibility
speed = mg.limb_speed_from_landmarks(wrists, conf, fps=result['fps'])
impacts = mg.impact_events(wrists, fps=result['fps'])
```

## Provenance

Source: *still standing* and Westney-comparisons studies (Jensenius) for `_mocap` — `read_qtm_tsv()` consolidates several near-duplicate QTM loaders copy-pasted across the study scripts; `compare_modality_envelopes()` is the MediaPipe-vs-mocap validation from the *still standing* study. `_posetools` is consolidated from the author's study extractors (*stillstanding*'s `mp_extract_westney.py`/`pose_motion.py` and the Westney-comparisons study's `concert_mediapipe.py`/`reh_pose.py`/`a1_labstage.py`) plus the cymbal-comparison study's markerless striking-wrist speed and kinematic impact detection (reimplemented from the paper's method description; the numeric defaults are that study's PROVISIONAL values for 120 Hz mocap hand data — tune per dataset).

## API docs

- [`_mocap` API reference](https://fourms.github.io/MGT-python/musicalgestures/_mocap/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_mocap.py)
- [`_posetools` API reference](https://fourms.github.io/MGT-python/musicalgestures/_posetools/) · [source](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/_posetools.py)
