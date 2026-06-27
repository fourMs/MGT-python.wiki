For complete documentation see **[Video Analysis](https://fourms.github.io/MGT-python/user-guide/video-analysis/)** on the docs site.

---

All video analysis methods are called on an `MgVideo` object and return a result you can display or chain into further methods.

## Available methods

- `motion()` — motion video + motiongrams + motion data + motion plot (returns `MgVideo`)
  - `motionvideo()` — motion video only
  - `motiondata()` — CSV data only
  - `motionplots()` — motion plot image only
  - `motiongrams()` — motiongrams only (returns `MgList`)
  - `motionscore()` — average VMAF motion score (returns `float`)
- `videograms()` — pixel intensity over time (returns `MgList`)
- `ssm()` — Self-Similarity Matrix on motiongrams (use `combine=True` for one H+V motion SSM), videograms, or audio features
- `subtract()` — background subtraction (returns `MgVideo`)
- `grid()` — frame strip preview image (returns `MgImage`)
- `history()` — overlaid past frames (returns `MgVideo`)
- `average()` / `blend()` — average or composited image (returns `MgImage`)
- `heatmap()` — where the video changes most (returns `MgImage`)
- `motiontempo()` — dominant movement tempo in Hz/BPM (returns `MgFigure`)
- `motionvectors()` — codec motion-vector visualisation (returns `MgVideo`)
- `eulerian()` — Eulerian Video Magnification, `mode='color'`/`'motion'` (returns `MgVideo`)
- `sonomotiongram()` — sonification of the motiongram (returns `MgAudio`)
- `stroboscope()` — chronophotography: silhouettes over time on one frame (returns `MgImage`)
- `silhouette_waterfall()` — silhouette projection stacked over time; `axes=False` for a clean render (returns `MgFigure`)
- `motionhistory()` — Motion History Image, recency of motion (returns `MgImage`)
- `spacetime_volume()` — 3D (x, y, t) silhouette point cloud (returns `MgFigure`)
- `pose()` — skeleton estimation; MediaPipe (default; fast on plain CPU, 33 landmarks) or OpenPose (multi-person); optional per-marker motion trails (`marker_history`) (returns `MgVideo`)
- `pose_waterfall()` — 3D spatio-temporal waterfall of pose markers in `(x, time, y)` space; `style='trajectories'` (default, continuous per-marker paths), `'markers'`, `'skeleton'`, or `'both'` (markers/skeleton at sampled time slices); `axes=False` for a clean render; a pose-based counterpart to `silhouette_waterfall()` (returns `MgFigure`)
- `flow.sparse()` — sparse optical flow (returns `MgVideo`)
- `flow.dense()` — dense optical flow (returns `MgVideo`)
- `blur_faces()` — face anonymisation (returns `MgVideo`)
- `warp_audiovisual_beats()` — beat-aligned video (returns `MgVideo`)
- `directograms()` — motion direction histogram (returns `MgFigure`)
- `impacts()` — visual onset envelopes (returns `MgFigure`)

## Quick example

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')

motion_video = mv.motion()
motion_video.show()
mv.show(key='horizontal')    # horizontal motiongram

motiongrams = mv.motiongrams()
motiongrams[0].show()   # horizontal
motiongrams[1].show()   # vertical
motiongrams.show(key='vertical')   # select a panel by orientation
```
