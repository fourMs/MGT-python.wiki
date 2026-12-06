<img align=right src="https://github.com/fourMs/MGT-python/assets/114316/596fa40b-6814-4fe4-adda-74af6283f28f">

The [Musical Gestures Toolbox for Python](https://github.com/fourMs/MGT-python) is a collection of high-level modules targeted at researchers working with video recordings. It includes visualisation techniques such as motion videos, motion history images, and motiongrams, which show video recordings from different temporal and spatial perspectives. It also includes basic computer vision analysis, such as extracting the quantity and centroid of motion, and using such features in analysis.

The toolbox targets music-related body motion (of musicians, dancers, and perceivers) but is equally helpful for other disciplines working with video recordings of humans, such as linguistics, pedagogy, psychology, medicine and sport science.

The toolbox is used by writing short Python commands, typically in a Jupyter notebook. The first
chapters assume no earlier programming experience.

## Start here

1. Try it in the browser, with nothing installed: the tutorial notebook
   [in Colab](https://colab.research.google.com/github/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb).
2. Install it on Windows, macOS or Linux: [Installation](0-‐-Installation).
3. Spend five minutes with the two example videos that come with the toolbox, a dancer
   and a pianist: the [Quick Start](https://fourms.github.io/MGT-python/quickstart/) on
   the docs site.
4. Read the course chapters in order, starting with [Video Basics](1-‐-Video-Basics).

If a term is new (motiongram, videogram, quantity of motion, pose estimation),
[Concepts](https://fourms.github.io/MGT-python/concepts/#terms) on the docs
site explains it in a few lines, and the
[Gallery](https://fourms.github.io/MGT-python/gallery/) shows a picture of each.

The [example scripts](https://github.com/fourMs/MGT-python/blob/master/examples/README.md)
in the repository run end to end, and the [documentation site](https://fourms.github.io/MGT-python/)
is the reference for every function.

The [release notes](https://github.com/fourMs/MGT-python/blob/master/docs/releases.md) and the [changelog](https://github.com/fourMs/MGT-python/blob/master/CHANGELOG.md) list what changed in each release.

## The course, chapter by chapter

The chapters go from the basics to looking, then to measuring and segmenting, and end with the
specialist formats. Later chapters assume the earlier ones. The
[documentation site](https://fourms.github.io/MGT-python/) holds the concepts and a quick
reference, and the wiki is the course.

### Basics

- [Installation](0-‐-Installation): Setup instructions for all platforms
- [Video Basics](1-‐-Video-Basics): Understanding video processing concepts
- [Loading Videos](2-‐-Loading-and-showing-videos): How to load and display videos
- [Preprocessing](3-‐-Preprocessing): Video preprocessing techniques

### Looking

- [Video Analysis](4-‐-Video‐based-Processes): Pictures of motion: motiongrams, density and recency, silhouettes, chronophotography
- [Filtering Effects](5-‐-The-Effects-of-Filtering): Understanding filter parameters
- [Output Management](6-‐-Figures,-Images,-Lists): Working with results
- [Function Chaining](7-‐-Chaining): Combining multiple operations
- [File Naming](8-‐-Output-File-Names): Output file conventions

### Measuring and segmenting

- [Audio Analysis](9-‐-Audio‐based-Processes): Audio processing functions
- [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture): Skeletons from video, landmark trajectories, postures and body parts over time, motion-capture files
- [Pulse, Cycles and Alignment](11-‐-Pulse,-Cycles-and-Alignment): Motion tempo and its levels in a video; peak-picking; stroke and cycle segmentation; lead and lag between two streams
- [Segmentation and Annotation](12-‐-Segmentation-and-Annotation): Turning a long recording into material a person can annotate

### Specialist toolkits and formats

- [Sound–Movement Analysis Toolkit](13-‐-Sound–Movement-Analysis-Toolkit): Functions that work on columns of numbers rather than video: quantity of motion from position, pose or accelerometer data; audio onsets, decay and brightness; postural sway, complexity and respiration rate
- [Working with ambiscape](14-‐-Working-with-ambiscape): Joint audio–video sessions: shared clock, device sync, 360-camera workflow
- [360 Video Anglegrams and AEM](15-‐-360-Video-Anglegrams-and-AEM): Directional motion analysis of 360 video, audio-energy overlays, per-direction views
- [Eye Tracking, Events and the Canvas](16-‐-Eye-Tracking,-Events-and-the-Canvas): A wearer's eye tracker on the video's clock, events tested against events, and a painting measured as a time series
- [People on Stage and Camera Motion](17-‐-People-on-Stage-and-Camera-Motion): Counting who is performing in a concert video, and separating camera pans, zooms and cuts from the performers' motion

## Backend

The speed and efficiency of the MGT are made possible by the excellent [FFmpeg](https://ffmpeg.org/) project. Many of the toolbox functions are Python wrappers/bindings on FFmpeg commands called in a subprocess.

## Problems

Report bugs and feature requests in the [issues](https://github.com/fourMs/MGT-python/issues) section.

## The other fourMs toolboxes

These are separate packages with separate release cycles. They are built to be used together
and share several implementations, so the same measure computed in two of them agrees.

| Toolbox | What it is for | Docs |
|---|---|---|
| [ambiscape](https://github.com/fourMs/ambiscape) | soundscapes: the sonic ambience of a place | [wiki](https://github.com/fourMs/ambiscape/wiki) |
| [musiscape](https://github.com/fourMs/musiscape) | music collections: comparing many tracks and albums | [wiki](https://github.com/fourMs/musiscape/wiki) |
| [micromotion](https://github.com/fourMs/micromotion) | human micromotion: quantity of motion from markers, accelerometers, belts and force plates | [wiki](https://github.com/fourMs/micromotion/wiki) |
| [avsegmenter](https://github.com/fourMs/avsegmenter) | whole concert and lecture recordings: segmentation, players, archival metadata | [repository](https://github.com/fourMs/avsegmenter) |


## Citing musicalgestures

The package is archived on Zenodo. Cite the CONCEPT DOI, which always resolves to the newest
version: [10.5281/zenodo.21965729](https://doi.org/10.5281/zenodo.21965729).

Where the exact behaviour matters, also name the version used. The
version-specific DOIs are listed on the Zenodo record. `CITATION.cff` in the
repository carries the same information in machine-readable form.

The design of the toolbox is described in Laczkó and Jensenius (2021):

- Laczkó, B., & Jensenius, A. R. (2021). Reflections on the Development of the Musical Gestures Toolbox for Python. *Proceedings of the Nordic Sound and Music Computing Conference*. http://urn.nb.no/URN:NBN:no-91935

## Reuse and boundaries

The documentation site lists the parts of this toolbox that work on their own, under [Reusable parts](https://fourms.github.io/MGT-python/#reusable-parts), and states [what the toolbox does not do](https://fourms.github.io/MGT-python/#what-it-does-not-do), with the packages that do it. To combine it with a toolbox outside the fourMs family, convert at the boundary. A pandas DataFrame is the common currency, and Kinetics Toolkit's `TimeSeries` and MNE's `Raw` both convert to and from one.
