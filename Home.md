![Eight MGT visualisations of one dance video: pose skeleton, motion image, multishot, time-coloured composite, motiongram, videogram, slitscan and quantity of motion](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/mgt_readme_collage.png)

<img align=right src="https://github.com/fourMs/MGT-python/assets/114316/596fa40b-6814-4fe4-adda-74af6283f28f">

The [Musical Gestures Toolbox for Python](https://github.com/fourMs/MGT-python) is a collection of high-level modules targeted at researchers working with video recordings. It includes visualisation techniques such as motion videos, motion history images, and motiongrams, which show video recordings from different temporal and spatial perspectives. It also includes basic computer vision analysis, such as extracting the quantity and centroid of motion, and using such features in analysis.

The toolbox targets music-related body motion (of musicians, dancers, and perceivers) but is equally helpful for other disciplines working with video recordings of humans, such as linguistics, pedagogy, psychology, medicine and sport science.

The toolbox is used by writing short Python commands, typically in a Jupyter notebook. The first
chapters assume no earlier programming experience.

## Start here

1. Try it in the browser, with nothing installed: the tutorial notebook
   [in Colab](https://colab.research.google.com/github/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb).
2. Install it on Windows, macOS or Linux: [Installation](00-‐-Installation).
3. Spend five minutes with the two example videos that come with the toolbox, a dancer
   and a pianist: the [Quick Start](https://fourms.github.io/MGT-python/quickstart/) on
   the docs site.
4. Read the course chapters in order, starting with [Video Basics](01-‐-Video-Basics).

If a term is new (motiongram, videogram, quantity of motion, landmark, `MgFigure`),
[Concepts](https://fourms.github.io/MGT-python/concepts/#terms) on the docs
site explains it in a few lines ([Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names) says which motiongram is which), and the
[Gallery](https://fourms.github.io/MGT-python/gallery/) shows a picture of each.

The [example scripts](https://github.com/fourMs/MGT-python/blob/master/examples/README.md)
in the repository run end to end, and the [documentation site](https://fourms.github.io/MGT-python/)
is the reference for every function.

The [release notes](https://github.com/fourMs/MGT-python/blob/master/docs/releases.md) and the [changelog](https://github.com/fourMs/MGT-python/blob/master/CHANGELOG.md) list what changed in each release.

## The course

The chapters go from the basics to looking, then to measuring and segmenting, and end with the
specialist formats. Later chapters assume the earlier ones, and each chapter names its
prerequisites. The
[documentation site](https://fourms.github.io/MGT-python/) holds the concepts and a quick
reference, and the wiki is the course.

### Basics

- [00 Installation](00-‐-Installation): installing the toolbox and FFmpeg on Windows, macOS and Linux
- [01 Video Basics](01-‐-Video-Basics): what a video file holds (frames, frame rate, compression) and how to record video for analysis
- [02 Loading and showing videos](02-‐-Loading-and-showing-videos): opening a file as an `MgVideo`, playing it and reading its metadata
- [03 Preprocessing](03-‐-Preprocessing): trimming, cropping, rotating and resampling before analysis

### Looking

- [04 Video-based Processes](04-‐-Video‐based-Processes): pictures of motion: motion videos, motiongrams, videograms, density and recency, silhouettes, chronophotography
- [05 The Effects of Filtering](05-‐-The-Effects-of-Filtering): what the motion threshold keeps and removes
- [06 Figures, Images, Lists](06-‐-Figures,-Images,-Lists): the result objects `MgFigure`, `MgImage` and `MgList`, and how to show, save and stack them; [chaining](06-‐-Figures,-Images,-Lists#chaining) several analysis steps into one line; [output file names](06-‐-Figures,-Images,-Lists#output-file-names), where results are written and what they are called

### Measuring and segmenting

- [09 Audio-based Processes](09-‐-Audio‐based-Processes): pictures and measures of the sound: waveform, spectrogram, tempo, beats, descriptors
- [10 Pose and Motion Capture](10-‐-Pose-and-Motion-Capture): skeletons from video, landmark trajectories, postures and body parts over time, motion-capture files
- [11 Pulse, Cycles and Alignment](11-‐-Pulse,-Cycles-and-Alignment): motion tempo and its levels in a video; peak-picking; stroke and cycle segmentation; lead and lag between two streams
- [12 Segmentation and Annotation](12-‐-Segmentation-and-Annotation): turning a long recording into material a person can annotate

### Specialist toolkits and formats

- [13 Sound–Movement Analysis Toolkit](13-‐-Sound–Movement-Analysis-Toolkit): functions that work on columns of numbers rather than video: quantity of motion from position, pose or accelerometer data; audio onsets, decay and brightness; postural sway, complexity and respiration rate
- [14 Working with ambiscape](14-‐-Working-with-ambiscape): joint audio–video sessions: shared clock, device sync, 360-camera workflow
- [15 360 Video: Anglegrams and AEM](15-‐-360-Video-Anglegrams-and-AEM): directional motion analysis of 360 video, audio-energy overlays, per-direction views
- [16 Eye Tracking, Events and the Canvas](16-‐-Eye-Tracking,-Events-and-the-Canvas): a wearer's eye tracker on the video's clock, events tested against events, and a painting measured as a time series
- [17 People on Stage and Camera Motion](17-‐-People-on-Stage-and-Camera-Motion): counting who is performing in a concert video, and separating camera pans, zooms and cuts from the performers' motion
- [18 Surveying a Lot of Material](18-‐-Surveying-a-Lot-of-Material): a first look at hours of video from the motion vectors the codec stored, the motionscape, and which files carry usable vectors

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
