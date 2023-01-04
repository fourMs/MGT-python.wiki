## Download

For standard use you only need to install the package from Pypi. You can also clone the repository or download the latest version from the [repository](https://github.com/fourMs/MGT-python).

## Installation

1. Install [Anaconda](https://www.anaconda.com/products/individual). This installs Python and all the libraries needed to run MGT. 
2. Install [FFmpeg](https://ffmpeg.org/download.html), the multimedia toolbox that MGT builds on. Make sure that the FFmpeg binaries - ffmpeg, ffplay and ffprobe - are added to your system path. If you download FFmpeg as a compressed folder, after you extract it you can find the binaries in the _/path/to/extracted_folder/bin_ folder.
3. Install the official version of MGT using pip: `pip install musicalgestures`.
4. Run the Jupyter Notebook that came with MGT to test that things work.

### Linux

On Linux (at least Ubuntu), you need to have some GStreamer plugins for working with h264-compressed video files. You can install them with:

`sudo apt-get install gstreamer1.0-plugins-base gstreamer1.0-plugins-ugly`

### Mac OS

On Mac OS, you can install FFmpeg via [Homebrew](https://brew.sh/):

`brew install ffmpeg`

If there is an error with creating symbolic links during the installation, try fixing it via `brew unlink vde`.
Additionally, you need to install wget to be able to download the [OpenPose](https://github.com/CMU-Perceptual-Computing-Lab/openpose) models:

`brew install wget`

## Windows

On Windows, you first need to download the [FFmpeg](https://www.gyan.dev/ffmpeg/builds/ffmpeg-git-full.7z) compressed folder. Unzip it, rename it to ffmpeg and move it into the root of your C: drive. Additionaly, you need to run `cmd` as an administrator (press The Windows key+R, type `cmd` and press Control+Shift+Enter) and set the environment path variable for ffmpeg by running the following command:

`setx /m PATH "C:\ffmpeg\bin;%PATH%"`

Restart your computer and verify the installation by running `ffmpeg -version`.

## Import

After you successfully installed `musicalgestures` and its dependencies, you can import it in Python:
```python
import musicalgestures
```
