<img align=right src="https://github.com/fourMs/MGT-python/assets/114316/596fa40b-6814-4fe4-adda-74af6283f28f">

The [Musical Gestures Toolbox for Python](https://github.com/fourMs/MGT-python) is a collection of high-level modules targeted at researchers working with video recordings. It includes visualisation techniques such as motion videos, motion history images, and motiongrams; techniques that, in different ways, allow for looking at video recordings from different temporal and spatial perspectives. It also includes basic computer vision analysis, such as extracting the quantity and centroid of motion, and using such features in analysis.

The toolbox targets music-related body motion (of musicians, dancers, and perceivers) but is equally helpful for other disciplines working with video recordings of humans, such as linguistics, pedagogy, psychology, and medicine.

The wiki reads in order: each chapter opens with the idea in plain words and then
deepens, so a dance student and a signal-processing researcher can start at the same
page and stop at different depths. Begin at [Installation](0-‐-Installation) and
[Video Basics](1-‐-Video-Basics); the later chapters assume the earlier ones. The newest
chapter, [People on Stage and Camera Motion](17-‐-People-on-Stage-and-Camera-Motion), counts
who is performing from a concert video and separates camera pans, zooms and cuts from the
performers' motion; before it, [Eye Tracking, Events and the Canvas](16-‐-Eye-Tracking,-Events-and-the-Canvas)
puts a wearer's eye tracker on the video's clock, tests events against events, and measures a
painting as a time series.

## Functionality

The Musical Gestures Toolbox contains functions to analyse and visualise video, audio, and motion capture data. There are three categories of functions:

- Preprocessing (trimming, cropping, colour adjustments, etc.)
- Visualisation (video playback, image display, plotting)
- Processing (videograms, average images, motion images, etc.)

## Related packages

[ambiscape](https://github.com/fourMs/ambiscape) (soundscapes and sound-event tagging), [musiscape](https://github.com/fourMs/musiscape) (music collections and concert segmentation) and [avsegmenter](https://github.com/fourMs/avsegmenter) (whole concert and lecture recordings: segmentation, players, archival metadata) build on this toolbox.

## Getting Started Options

1. [Quick Start Tutorial](https://github.com/fourMs/MGT-python/blob/master/docs/quickstart.md)
2. [Jupyter Notebook](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb)–can also be run [in Colab](https://colab.research.google.com/github/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb)
3. [Examples Overview](https://github.com/fourMs/MGT-python/blob/master/examples/README.md)
4. [Complete Documentation Site](https://fourms.github.io/MGT-python/)

What changed in each release is kept in one place, the [release notes](https://github.com/fourMs/MGT-python/blob/master/docs/releases.md) and the [changelog](https://github.com/fourMs/MGT-python/blob/master/CHANGELOG.md), rather than repeated here.

## The course, chapter by chapter

The chapters read in order: basics first, then looking, then measuring and
segmenting, then annotating, and the special formats last. Later chapters assume the
earlier ones. Concepts and quick reference live on the
[documentation site](https://fourms.github.io/MGT-python/); this wiki is where the
toolbox is taught.

### Basics

- [Installation](0-‐-Installation) - Setup instructions for all platforms
- [Video Basics](1-‐-Video-Basics) - Understanding video processing concepts
- [Loading Videos](2-‐-Loading-and-showing-videos) - How to load and display videos
- [Preprocessing](3-‐-Preprocessing) - Video preprocessing techniques

### Looking

- [Video Analysis](4-‐-Video‐based-Processes) - Motion analysis and visualisation
- [Filtering Effects](5-‐-The-Effects-of-Filtering) - Understanding filter parameters
- [Output Management](6-‐-Figures,-Images,-Lists) - Working with results
- [Function Chaining](7-‐-Chaining) - Combining multiple operations
- [File Naming](8-‐-Output-File-Names) - Output file conventions

### Measuring and segmenting

- [Audio Analysis](9-‐-Audio‐based-Processes) - Audio processing functions
- [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture) - `MgVideo.pose()` skeleton rendering; landmark-trajectory extraction; pose-derived limb speed/impacts; QTM mocap I/O
- [Pulse, Cycles and Alignment](11-‐-Pulse,-Cycles-and-Alignment) - Canonical peak-picker; stroke/cycle segmentation and accelerando fitting; lead/lag estimation, event matching, cross-source agreement
- [Segmentation and Annotation](12-‐-Segmentation-and-Annotation) - Turning a long recording into material a person can annotate

### Specialist toolkits and formats

- [Motion, Audio and Posturography Toolkit](13-‐-Motion,-Audio-and-Posturography-Toolkit) - Band-limited QoM cores for position/pose/accelerometer data; scipy-only audio RMS/flux onsets, T60 decay, attack spectral centroid; sway metrics, complexity/dynamics measures, respiration rate — signal-level numpy/scipy functions from the *ro*, *still standing*, Westney-comparisons and cymbal-comparison studies (Jensenius)
- [Working with ambiscape](14-‐-Working-with-ambiscape) - Joint audio–video sessions: shared clock, device sync, 360-camera workflow
- [360 Video Anglegrams and AEM](15-‐-360-Video-Anglegrams-and-AEM) - Directional motion analysis of 360 video, audio-energy overlays, per-direction views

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

Where the exact behaviour matters, name the version you ran as well; the
version-specific DOIs are listed on the Zenodo record. `CITATION.cff` in the
repository carries the same information in machine-readable form.

## Reuse and boundaries

The README lists the parts of this toolbox that work on their own, under "What you can reuse", and states what the toolbox does not do, with the packages that do it. When you combine it with a toolbox outside the fourMs family, convert at the boundary: a pandas DataFrame is the common currency, and Kinetics Toolkit's `TimeSeries` and MNE's `Raw` both convert to and from one.
