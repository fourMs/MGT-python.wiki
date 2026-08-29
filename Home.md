<img align=right src="https://github.com/fourMs/MGT-python/assets/114316/596fa40b-6814-4fe4-adda-74af6283f28f">

The [Musical Gestures Toolbox for Python](https://github.com/fourMs/MGT-python) is a collection of high-level modules targeted at researchers working with video recordings. It includes visualisation techniques such as motion videos, motion history images, and motiongrams; techniques that, in different ways, allow for looking at video recordings from different temporal and spatial perspectives. It also includes basic computer vision analysis, such as extracting the quantity and centroid of motion, and using such features in analysis.

The toolbox targets music-related body motion (of musicians, dancers, and perceivers) but is equally helpful for other disciplines working with video recordings of humans, such as linguistics, pedagogy, psychology, and medicine.

The wiki reads in order: each chapter opens with the idea in plain words and then
deepens, so a dance student and a signal-processing researcher can start at the same
page and stop at different depths. Begin at [Installation](0-‐-Installation) and
[Video Basics](1-‐-Video-Basics); the later chapters assume the earlier ones.

## Functionality

The Musical Gestures Toolbox contains functions to analyse and visualise video, audio, and motion capture data. There are three categories of functions:

- Preprocessing (trimming, cropping, colour adjustments, etc.)
- Visualisation (video playback, image display, plotting)
- Processing (videograms, average images, motion images, etc.)

## Getting Started Options

1. [Quick Start Tutorial](https://github.com/fourMs/MGT-python/blob/master/docs/quickstart.md)
2. [Jupyter Notebook](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb)–can also be run [in Colab](https://colab.research.google.com/github/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb)
3. [Examples Overview](https://github.com/fourMs/MGT-python/blob/master/examples/README.md)
4. [Complete Documentation Site](https://fourms.github.io/MGT-python/)

What changed in each release is kept in one place, the [release notes](https://github.com/fourMs/MGT-python/blob/master/docs/releases.md) and the [changelog](https://github.com/fourMs/MGT-python/blob/master/CHANGELOG.md), rather than repeated here.

## Wiki Navigation

This wiki provides detailed documentation for individual MGT functions:

- [Installation](0-‐-Installation) - Setup instructions for all platforms
- [Video Basics](1-‐-Video-Basics) - Understanding video processing concepts
- [Loading Videos](2-‐-Loading-and-showing-videos) - How to load and display videos
- [Preprocessing](3-‐-Preprocessing) - Video preprocessing techniques
- [Video Analysis](4-‐-Video‐based-Processes) - Motion analysis and visualisation
- [Audio Analysis](5-‐-Audio‐based-Processes) - Audio processing functions
- [Output Management](6-‐-Figures,-Images,-Lists) - Working with results
- [Filtering Effects](7-‐-The-Effects-of-Filtering) - Understanding filter parameters
- [Function Chaining](8-‐-Chaining) - Combining multiple operations
- [File Naming](9-‐-Output-File-Names) - Output file conventions

### Sound–Motion Analysis Toolkit

Signal-level numpy/scipy functions (mostly not `MgVideo`/`MgAudio` methods) for the *ro*, *still standing*, Westney-comparisons and cymbal-comparison studies (Jensenius):

- [Pulse, Cycles and Alignment](10-‐-Pulse,-Cycles-and-Alignment) - Canonical peak-picker; stroke/cycle segmentation and accelerando fitting; lead/lag estimation, event matching, cross-source agreement
- [Motion, Audio and Posturography Toolkit](11-‐-Motion,-Audio-and-Posturography-Toolkit) - Band-limited QoM cores for position/pose/accelerometer data; scipy-only audio RMS/flux onsets, T60 decay, attack spectral centroid; sway metrics, complexity/dynamics measures, respiration rate
- [Pose and Motion Capture](12-‐-Pose-and-Motion-Capture) - `MgVideo.pose()` skeleton rendering; MediaPipe landmark-trajectory extraction; pose-derived limb speed/impacts; QTM mocap I/O

### 360 Video and Joint Sessions

- [Working with ambiscape](13-‐-Working-with-ambiscape) - Joint audio-visual sessions: shared clock, device sync, 360-camera workflow
- [360 Video Anglegrams and AEM](14-‐-360-Video-Anglegrams-and-AEM) - Directional motion analysis of 360 video, audio-energy overlays, per-direction views
- [Segmentation and Annotation](15-‐-Segmentation-and-Annotation) - Turning a long recording into material a person can annotate

## Backend

The speed and efficiency of the MGT are made possible by the excellent [FFmpeg](https://ffmpeg.org/) project. Many of the toolbox functions are Python wrappers/bindings on FFmpeg commands called in a subprocess.

## Problems

Please help improve the toolbox by adding bugs and feature requests in the [issues](https://github.com/fourMs/MGT-python/issues) section.

## The other fourMs toolboxes

Separate packages with separate release cycles, built to be used together and sharing
several implementations, so the same measure computed in two of them agrees.

| Toolbox | What it is for | Docs |
|---|---|---|
| [ambiscape](https://github.com/fourMs/ambiscape) | soundscapes: the sonic ambience of a place | [wiki](https://github.com/fourMs/ambiscape/wiki) |
| [musiscape](https://github.com/fourMs/musiscape) | music collections: comparing many tracks and albums | [wiki](https://github.com/fourMs/musiscape/wiki) |
| [micromotion](https://github.com/fourMs/micromotion) | human micromotion: quantity of motion from markers, accelerometers, belts and force plates | [wiki](https://github.com/fourMs/micromotion/wiki) |


## Citing musicalgestures

The package is archived on Zenodo. Cite the CONCEPT DOI, which always resolves to the newest
version: [10.5281/zenodo.21949007](https://doi.org/10.5281/zenodo.21949007).

Where the exact behaviour matters, name the version you ran as well—version 1.11.1 is
[10.5281/zenodo.21949008](https://doi.org/10.5281/zenodo.21949008). `CITATION.cff` in the
repository carries the same information in machine-readable form.
