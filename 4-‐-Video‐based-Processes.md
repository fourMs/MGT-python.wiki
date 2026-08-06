For complete documentation see [Video Analysis](https://fourms.github.io/MGT-python/user-guide/video-analysis/) on the docs site.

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
- `motiondescriptors()` — scalar movement descriptors from the quantity-of-motion signal: motion energy, smoothness (SPARC — spectral arc length), entropy, and spectral descriptors (dominant frequency + spectral centroid) (returns `MgFigure`)
- `motionvectors()` — codec motion-vector visualisation (returns `MgVideo`)
- `eulerian()` — Eulerian Video Magnification, `mode='color'`/`'motion'` (returns `MgVideo`)
- `sonomotiongram()` — sonification of the motiongram (returns `MgAudio`)
- `stroboscope()` — chronophotography: silhouettes over time on one frame (returns `MgImage`)
- `silhouette_waterfall()` — silhouette projection stacked over time; `axes=False` for a clean render (returns `MgFigure`)
- `motionhistory()` — Motion History Image, recency of motion (returns `MgImage`)
- `spacetime_volume()` — 3D (x, y, t) silhouette point cloud (returns `MgFigure`)
- `pose()`, `pose_waterfall()`, `pose_segments()`, `pose_center()`, `pose_distance()` — skeleton estimation and the plots derived from it, documented with their options and renders on [Pose and Motion Capture](12-‐-Pose-and-Motion-Capture)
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

## Audio–movement analysis

These `MgVideo` methods compare a single performer's sound with their movement (the video must have an audio track). Each returns an `MgFigure` with numeric results in `.data`; most also save a CSV.

- `tempo_similarity()` — audio tempo vs. movement tempo: BPM, ratio + nearest harmonic, cross-correlation peak/lag, zero-lag correlation
- `phase_synchrony(fmin=0.5, fmax=4.0)` — band-passes audio onset + movement QoM to the tempo band and compares instantaneous phases (Hilbert); reports the phase-locking value (PLV, 0–1) + a polar phase-difference histogram
- `structure_comparison(n=200)` — audio self-similarity matrix (MFCC) vs. movement SSM (frame appearance) + absolute difference map; structural-agreement score
- `body_audio_coupling()` — correlates each pose marker's speed with the audio onset envelope; body map + ranked bar chart + CSV
- `dynamics_coupling(max_lag=2.0)` — audio loudness (RMS) vs. quantity of motion; zero-lag and best-lag correlation; overlay + scatter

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
