What does installing the toolbox involve? Two things: Python, which runs the analysis,
and FFmpeg, which reads and writes the video files. On most machines, the toolbox
installs with one line in a terminal. The rest of the instructions cover machines that
differ from the common case.

The toolbox works on Linux, macOS and Windows.

## Try it first, with nothing installed

The tutorial notebook runs in Google Colab, in the browser. Open it
[in Colab](https://colab.research.google.com/github/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb),
uncomment and run the first code cell (it installs the toolbox and FFmpeg in the Colab
session), restart the session when Colab asks, and run the cells in order. The notebook
shows what the toolbox does before it is installed on a local computer.

## Installation

1. Python: the toolbox needs Python 3.10 or newer and is tested on 3.10 to 3.14. [Anaconda](https://www.anaconda.com/download) is a common starting point, since it includes Python, Jupyter and many other libraries. The installer from [python.org](https://www.python.org/downloads/) also works.
2. FFmpeg: the toolbox uses many functions from the multimedia library [FFmpeg](https://ffmpeg.org/download.html). The [OS-specific instructions](#os-specific-installation-instructions) cover each platform.
3. The toolbox: open a terminal (Terminal on macOS, the Anaconda Prompt or PowerShell on Windows) and type `pip install musicalgestures`. This also pulls in the other Python libraries it needs (e.g. pandas, numpy, librosa).
4. Check: start Python or IPython and type `import musicalgestures as mg`. If no error appears, the toolbox is installed.
5. First steps: run the [tutorial notebook](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb) in Jupyter, or follow the [Quick Start](https://fourms.github.io/MGT-python/quickstart/) on the docs site. Both use the two example videos that come with the toolbox, so no other footage is needed.

## Download

The latest version of the toolbox, which may not yet be released on PyPI, can be downloaded from [the repository](https://github.com/fourMs/MGT-python) as a zip file or with git:

    git clone https://github.com/fourMs/MGT-python.git

Then install it by typing `pip install .` in the folder with the files.

For standard use, the PyPI install in the [Installation](#installation) section is recommended.

## OS-specific installation instructions

### Linux

Install FFmpeg with:

`sudo apt install ffmpeg`

Some GStreamer plugins are also needed for h264-compressed video files:

`sudo apt install gstreamer1.0-plugins-base gstreamer1.0-plugins-ugly`

### macOS

On macOS, install FFmpeg via [Homebrew](https://brew.sh/):

`brew install ffmpeg`

If creating symbolic links fails during the installation, try `brew unlink vde`.

### Windows

The shortest route is the Windows package manager. Open PowerShell, type `winget install Gyan.FFmpeg`, and then open a new terminal so that it finds FFmpeg. To install it by hand, download the [FFmpeg](https://www.gyan.dev/ffmpeg/builds/ffmpeg-git-full.7z) compressed folder. Unzip it, rename it to ffmpeg, and move it to the root of the C: drive. Then run `cmd` as an administrator (press the Windows key+R, type `cmd`, and press Control+Shift+Enter) and set the environment path variable for FFmpeg with this command:

`setx /m PATH "C:\ffmpeg\bin;%PATH%"`

Restart the computer and verify the installation by running `ffmpeg -version`.


## Pose models

For the default MediaPipe backend, install the optional extra with `pip install "musicalgestures[pose]"` (the quotation marks keep the square brackets from being read by the shell, which zsh on macOS needs). Model weights are downloaded automatically on first use via Python's `urllib` (cross-platform, no `wget` or download scripts required).

Which pose backends run depends on the OpenCV version. On OpenCV 5, only MediaPipe does.
[Pose estimation](https://fourms.github.io/MGT-python/installation/#pose-estimation) on the docs
site gives the details, and [Pose and Motion Capture](10-‐-Pose-and-Motion-Capture) shows what
the backends return.

## Optional extras

- `pip install "musicalgestures[pose]"`: MediaPipe, for the default `pose()` backend and `extract_pose_landmarks()`
- `pip install "musicalgestures[soundscape]"`: ambiscape, for the joint audio–video workflow on [Working with ambiscape](14-‐-Working-with-ambiscape)

The [installation page](https://fourms.github.io/MGT-python/installation/#optional-dependencies-extras) on the docs site lists every extra, GPU acceleration, and troubleshooting for common errors.