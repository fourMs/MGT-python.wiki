<img align=right src="https://github.com/fourMs/MGT-python/assets/114316/596fa40b-6814-4fe4-adda-74af6283f28f">

The [Musical Gestures Toolbox for Python](https://github.com/fourMs/MGT-python) is a collection of high-level modules targeted at researchers working with video recordings. It includes visualization techniques such as motion videos, motion history images, and motiongrams; techniques that in different ways, allow for looking at video recordings from different temporal and spatial perspectives. It also includes basic computer vision analysis, such as extracting quantity and centroid of motion and using such features in analysis.

The toolbox was originally developed to analyze music-related body motion (musicians, dancers and perceivers), but is equally useful for other disciplines working with video recordings of humans, such as linguistics, pedagogy, psychology, and medicine.

## FFmpeg

The speed and efficiency of the tools in `musicalgestures` is possible thanks to the amazing [FFmpeg](https://ffmpeg.org/) project. Many of the functions in `musicalgestures` are in fact our Python wrappers/bindings on FFmpeg (FFplay, and FFprobe) commands called in a subprocess.

## Functions

The Musical Gestures Toolbox contains functions to analyze and visualize video, audio, and motion capture data. There are three categories of functions:

- Preprocesses (time-period extraction, time dilation, color management, etc)
- Processes (motion, history, optical flow, pose estimation, etc)
- Visualization functions (video playback, image display, plotting)

Look at the [MusicalGesturesToolbox.ipynb](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb) to get an idea about how to use the toolbox. (Note that it might not display successfully online on GitHub due to its large size.) You can also run the notebook [in Colab](https://colab.research.google.com/github/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb).

## Problems

These are some of the known issues. Please help improve the toolbox by adding bugs and feature requests in the [issues](https://github.com/fourMs/MGT-python/issues) section.
