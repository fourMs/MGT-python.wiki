360 video wraps the whole scene around the camera, so *where* something moves becomes as interesting as *how much*. `Mg360Video` adds two directional analyses to the flattening and stitching workflow, the visual anglegram and the Audio Energy Map (AEM) overlay. Both follow Jinyue Guo's PhD work in the AMBIENT project (RITMO, University of Oslo) and his [ambiviz](https://github.com/fisheggg/ambiviz) toolbox. The camera-by-camera ingest table is in [Working with ambiscape](14-‐-Working-with-ambiscape).

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes) for the motiongram ([Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names) compares the x and y motiongrams) and [09 Audio-based Processes](09-‐-Audio‐based-Processes) for the spectrogram.

## Loading 360 video

`Mg360Video` detects the projection when none is named. Spherical metadata (GoPro MAX exports, Insta360 Studio, Garmin, RICOH app), the `.360` extension, or a 2:1 frame all resolve automatically. How the cameras' video formats differ is measured in Guo et al. (2024).

```python
import musicalgestures as mg

v = mg.Mg360Video('walkaround.mp4')                  # auto-detected equirectangular
v = mg.Mg360Video('GS010008.360', 'gopro_360')       # or name the projection explicitly
v.convert_projection('equirect')                     # flatten if needed
```

## The anglegram: motion by direction

On an equirectangular frame the horizontal pixel axis *is* the azimuth axis. The anglegram collapses each inter-frame difference over image rows (weighted by cos(latitude), so the stretched poles do not dominate) into motion energy per azimuth, and stacks the columns over time. The result is a time × azimuth heat map that reads like a spectrogram with directions in place of frequencies.

```python
ag = v.anglegram()                    # MgFigure; writes <name>_anglegram.png
ag.data['anglegram']                  # (n_bins, T-1) motion energy matrix
ag.data['azimuth']                    # bin centers in degrees
```

|![Anglegram of a synthetic 360 clip](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/anglegram.png)|
|:-:|
|*Anglegram of a synthetic equirectangular clip: a bright source orbits the camera once (the diagonal trace) while a flickering doorway sits at azimuth −90° (the horizontal band)*|

The y-axis defaults to the ambisonic convention (+90° = left of the camera, counterclockwise from front), which is what ambiscape's audio anglegram uses, so the two figures compare directly. Pass `azimuth_convention='image'` to keep azimuth increasing with image x. Whether the flip is right for a given rig depends on how camera and microphone were mounted. Verify it with a clap from a known direction.

## The AEM overlay: sound over pixels

The audio side arrives through a file only. Ambiscape (or any other tool) exports it, and MGT renders it. The expected format is a CSV/TSV with a header naming `time` (s), `azimuth` (degrees, ambisonic convention), and `energy` (linear, or `level_db` in dB) columns, with one sample per row, sparse or dense (see `load_aem` in the API reference).

```python
v.aem_overlay('aem.tsv', on='anglegram')   # visual motion in grey, audio energy in colour
v.aem_overlay('aem.tsv', on='video')       # translucent heat strip along the bottom of every frame
```

|![Anglegram with AEM overlay](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/anglegram_aem.png)|
|:-:|
|*`aem_overlay(on='anglegram')`: visual motion in grey, audio energy in colour, on shared time and azimuth axes*|

On the video, the strip's horizontal position is azimuth (aligned with the equirectangular longitude axis) and its colour and opacity follow the audio energy around that moment. A sounding doorway lights up the strip under the doorway.

|![AEM heat strip on the video](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/aem_overlay.gif)|
|:-:|
|*`aem_overlay(on='video')`: the strip along the bottom lights up under the azimuth the sound comes from*|

## Per-direction analysis with `view()`

Any standard MGT analysis can run on one direction of the scene. `view()` extracts a rectilinear (perspective) crop as a regular `MgVideo`, without touching the source object.

```python
front = v.view(yaw=0, h_fov=90, v_fov=60)
front.motiongrams()
front.pose()
```

## See also

- [Working with ambiscape](14-‐-Working-with-ambiscape): shared clock, device sync, who ingests what
- API reference: [_anglegram](https://fourms.github.io/MGT-python/musicalgestures/_anglegram/) and [_360video](https://fourms.github.io/MGT-python/musicalgestures/_360video/)
- [Video Analysis](https://fourms.github.io/MGT-python/user-guide/video-analysis/) on the docs site: task snippets for the 360 methods alongside all other video analysis
- [Guo's ambiviz](https://github.com/fisheggg/ambiviz): the audio-side AEM/anglegram origin

## References

- Guo, J., Riaz, M., & Jensenius, A. R. (2024). Comparing Four 360-Degree Cameras for Spatial Video Recording and Analysis. *Proceedings of the 21st Sound and Music Computing Conference*, 309–315. https://doi.org/10.5281/zenodo.14339096
