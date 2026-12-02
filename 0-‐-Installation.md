For complete documentation see [Installation](https://fourms.github.io/MGT-python/installation/) on the docs site.

---

What does installing the toolbox involve? Two things: Python, which runs the analysis,
and FFmpeg, which reads and writes the video files. If you have never installed a
Python package before, the short version is one line in a terminal, and everything on
this page beyond that line is for when something on your machine differs from the
common case.

The toolbox works on Linux, macOS and Windows.

## Try it first, with nothing installed

The tutorial notebook runs in Google Colab, in the browser. Open it
[in Colab](https://colab.research.google.com/github/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb),
uncomment and run the first code cell (it installs the toolbox and FFmpeg in the Colab
session), restart the session when Colab asks, and run the cells in order. This is a good
way to see what the toolbox does before installing it on your own computer.

## Installation

1. Python: the toolbox needs Python 3.10 or newer. If you do not know where to start, install [Anaconda](https://www.anaconda.com/download), which gives you Python, Jupyter and many other useful libraries, or the installer from [python.org](https://www.python.org/downloads/).
2. FFmpeg: the toolbox uses many functions from the multimedia library [FFmpeg](https://ffmpeg.org/download.html). See below for OS-specific install advice.
3. The toolbox: open a terminal (Terminal on macOS, the Anaconda Prompt or PowerShell on Windows) and type `pip install musicalgestures`. This also pulls in the other Python libraries it needs (e.g. pandas, numpy, librosa).
4. Check: start Python or IPython and type `import musicalgestures as mg`. If no error appears, the toolbox is installed.
5. First steps: run the [tutorial notebook](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb) in Jupyter, or follow the [Quick Start](https://fourms.github.io/MGT-python/quickstart/) on the docs site. Both use the two example videos that come with the toolbox, so you need no footage of your own.

## Download

If you want to download the latest version of the toolbox (which may not yet have been released on PyPi), you can download the latest version from [the repository](https://github.com/fourMs/MGT-python) as a zip file or using git: 

    git clone https://github.com/fourMs/MGT-python.git

Then, you need to install it by typing `pip install . ` from the location of the files. 

For standard use, however, the PyPi install option (above) is recommended. 

## OS-specific installation instructions

### Linux

You can install FFmpeg with: 

`sudo apt install ffmpeg`

You must also have some GStreamer plugins for working with h264-compressed video files:

`sudo apt install gstreamer1.0-plugins-base gstreamer1.0-plugins-ugly`

### macOS

On macOS, you can install FFmpeg via [Homebrew](https://brew.sh/):

`brew install ffmpeg`

If there is an error with creating symbolic links during the installation, try fixing it via `brew unlink vde`.

### Windows

The shortest route is the Windows package manager: open PowerShell and type `winget install Gyan.FFmpeg`, then open a new terminal so that it finds FFmpeg. To install it by hand instead, you first need to download the [FFmpeg](https://www.gyan.dev/ffmpeg/builds/ffmpeg-git-full.7z) compressed folder. Unzip it, rename it to ffmpeg, and move it to the root of your C: drive. Additionally, you need to run `cmd` as an administrator (press The Windows key+R, type `cmd`, and press Control+Shift+Enter) and set the environment path variable for FFmpeg by running the following command:

`setx /m PATH "C:\ffmpeg\bin;%PATH%"`

Restart your computer and verify the installation by running `ffmpeg -version`.


## Pose models

For the default MediaPipe backend, install the optional extra with `pip install "musicalgestures[pose]"` (the quotation marks keep the square brackets from being read by the shell, which zsh on macOS needs). Model weights are downloaded automatically on first use via Python's `urllib` (cross-platform, no `wget` or download scripts required).

**On OpenCV 5, MediaPipe is not optional.** OpenCV removed its Caffe importer in 5.0, and the OpenPose backends (`body_25`, `coco`, `mpi`) are Caffe models, so they cannot run there at all. Without MediaPipe installed, `pose()` raises a `MgDependencyError` naming the two ways out: install MediaPipe, or install OpenCV 4 (`pip install 'opencv-python<5'`) if you need the OpenPose skeletons. The two backends are not interchangeable: MediaPipe returns 33 landmarks against BODY_25's 25, so switching changes what the columns mean.

On OpenCV 4 the fallback still works: without MediaPipe, `pose()` uses the OpenPose `body_25` backend, which auto-downloads its weights on first use. See [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture) for pose rendering, landmark-trajectory extraction, and motion-capture I/O documentation.

## Optional extras

- `pip install "musicalgestures[pose]"`: MediaPipe, for the default `pose()` backend and `extract_pose_landmarks()`
- `pip install "musicalgestures[soundscape]"`: ambiscape, for the joint audio–video workflow on [Working with ambiscape](14-‐-Working-with-ambiscape)

The [installation page](https://fourms.github.io/MGT-python/installation/#optional-dependencies-extras) on the docs site lists every extra, GPU acceleration, and troubleshooting for common errors.