The MG Toolbox is being developed on the latest Linux, OSX, and Windows versions and should work well on all platforms. 

## Installation

1. Python: the toolbox relies on Python 3, so you must install that on your system. If you don't know where to start, we suggest installing [Anaconda](https://www.anaconda.com/products/individual). Then you get Python and many other useful libraries to run MGT. 
2. FFmpeg: the toolbox uses many functions from the multimedia library [FFmpeg](https://ffmpeg.org/download.html). See below for OS-specific install advice.
3. MGT: install the latest release of MGT using pip: `pip install musicalgestures`. This will also pull in some other relevant Python libraries (e.g., pandas, numpy, librosa). 
4. iPython: to check whether the toolbox is installed properly, you can run `import musicalgestures as mg` in an iPython window. 
5. Jupyter: to properly test the toolbox, run the [example Jupyter Notebook](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb).

## Download

If you want to download the latest version of the toolbox (which may not yet have been released on PyPi), you can download the latest version from [the repository](https://github.com/fourMs/MGT-python) as a zip file or using git: 

    git clone https://github.com/fourMs/MGT-python.git

Then, you need to install it by typing `pip install . ` from the location of the files. 

For standard use, however, we suggest to use the PyPi install option (above). 

## OS-specific installation instructions

### Linux

You can install FFmpeg with: 

`sudo apt install ffmpeg`

You must also have some GStreamer plugins for working with h264-compressed video files:

`sudo apt install gstreamer1.0-plugins-base gstreamer1.0-plugins-ugly`

### Mac OS

On Mac OS, you can install FFmpeg via [Homebrew](https://brew.sh/):

`brew install ffmpeg`

If there is an error with creating symbolic links during the installation, try fixing it via `brew unlink vde`.
Additionally, you need to install wget to be able to download the [OpenPose](https://github.com/CMU-Perceptual-Computing-Lab/openpose) models:

`brew install wget`

### Windows

On Windows, you first need to download the [FFmpeg](https://www.gyan.dev/ffmpeg/builds/ffmpeg-git-full.7z) compressed folder. Unzip it, rename it to ffmpeg, and move it to the root of your C: drive. Additionally, you need to run `cmd` as an administrator (press The Windows key+R, type `cmd`, and press Control+Shift+Enter) and set the environment path variable for FFmpeg by running the following command:

`setx /m PATH "C:\ffmpeg\bin;%PATH%"`

Restart your computer and verify the installation by running `ffmpeg -version`.


## Problems

Please help us improve the documentation of the toolbox by adding a comment in the [issues](https://github.com/fourMs/MGT-python/issues) section.Before moving on with introducing the specifics of the MG Toolbox, we will give a quick introduction to video files and formats. 

For researchers interested in studying humans and human motion, a regular video recording is often the easiest, fastest, and cheapest " motion capture" solution. Nowadays, everyone can access reasonably high-quality video cameras, even on their mobile phones. The cost of professional-quality video cameras is also within reach for many researchers.

One of the positive things about video analysis is that it opens a broad range of analysis techniques, from purely qualitative to purely quantitative methods. For example, having a video recording that can be played back multiple times and at various speeds is very useful for visual inspection. And, as we shall see later, even a regular video recording can be used to extract meaningful quantitative motion data. Furthermore, it is common to use video recordings as a reference with sensor-based motion-tracking technologies. In such cases, the video recording can help qualitatively interpret numerical results.

## What is a video file?

Let us start by understanding more about what a video file contains. Find a video file on your computer, for example, the file *dance.avi* from the MGT example folder. On most systems (Linux, Mac, Windows), you should see some basic information about the video content by selecting something like "properties" from the file inspector.

- What are the dimensions?
- What is the framerate?
- What type of compression is used?

The important thing to understand here is that a digital video file can be seen as a series of still images. This allows various types of mathematical operations to be done on the file.

This is a typical file dialogue with information about a file:

![Video file information](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/video_info_320.png)

Here, we can see the dimensions (640 pixels wide, 480 pixels tall) and framerate (30 frames per second).

## Compression

The video file's properties above show that the video stream has been compressed with the H.264 standard. This is the most common video compression codec these days. It is a *lossy codec*, meaning it throws away lots of data when compressing the file. The H.264 standard is also a *time-based* compression codec, meaning that it compares frames over time and only stores the information that changes between so-called keyframes. This is an efficient way of creating good-looking videos, but it is less ideal for analytical purposes.

For analysis, we often prefer Motion JPEG (MJPEG), a format that stores a complete image for each frame. This leads to larger video files but faster and easier processing.

In MGT, we rely on the fast and versatile [FFmpeg](https://ffmpeg.org/) that enables us to work with basically any video encoder or container. For some functions that rely more on computer vision techniques or render text-based analysis from a video, we rely on [OpenCV](https://github.com/opencv/opencv). Since the latter works best with MJPEG encoding and .AVI containers, your videos will automatically convert to this format if you use those functions.

## Video as a stream of numbers

As this figure illustrates, a video file is just a series of matrices with numbers:

![A video file is just a collection of numbers](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/digital-video.png)

Each pixel is stored in a standard video file with a number between 0 and 255, where 0 means black and 255 means white. Color files have four planes, while greyscale images only need one plane.


## Recording video for analysis

Remember that a video recording meant for analytical purposes is quite different from a video recording shot for documentary or artistic purposes. The latter type of video is usually based on creating an aesthetically pleasing result, which often includes continuous variation in the shots through changes in the lighting, background, zooming, panning, etc. A video recording for analysis is quite the opposite: it is best to record it in a controlled studio or lab setting with as few camera changes as possible. This ensures that it is the *content* of the recording, that is, the human motion, which is in focus, not the motion of the camera or the environment.

Even though a controlled environment may be the best choice from a purely scientific point of view, it is possible to obtain useful recordings for analytical purposes also out in the field. This, however, requires some planning and attention to detail. Here are a few things to consider:

-   **Foreground/background:** Place the subject in front of a background that is as plain as possible so it is possible to discern easily between the important and non-important elements in the image. Avoid backgrounds with moving objects since these may influence the analysis.

-   **Lighting:** Avoid changing lights, as they will influence the final video. It may be worth recording with an infrared camera in dark locations or if the lights change rapidly (such as in a disco or club concert). Some consumer cameras have a "night mode" that serves the same purpose. Even though such recordings' visual results may be unsatisfactory, they can still work well for computer-based motion analysis.

-   **Camera placement:** Place the camera on a tripod, and avoid moving the camera while recording. Panning and zooming make it more challenging to analyze the content of the recordings later. If both overview images and close-ups are needed, using two (or more) cameras to capture different parts of the scene in question is better.

-   **Image quality:** It is always best to record at the highest possible spatial (number of pixels), temporal (frames per second), and compression (format and ratio) settings the camera allows for. However, the most important thing is to find a balance between image quality, file size, and processing time.

As mentioned, a video recording can be used as the starting point for qualitative and quantitative analysis. We will look at several possibilities, moving from more qualitative visualization methods to advanced motion capture techniques.To work with video files in `musicalgestures`, we use the `MgVideo` class. It is responsible for pointing to the file location, performing all preprocessing steps, or keeping tabs on alternate versions of the same file (like .avi and .mp4). All the more advanced processing functions are methods of the `MgVideo`. For more detailed information, visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/MODULES.md). 

Below we show how you can `load`, `show`, or obtain `info` about videos:

- [`load`](#load): Load a video to a `MgVideo` object.
- [`show`](#show): Watch a video file.
- [`info`](#info): Get technical metadata from video, audio, and format.

## <a name="load"></a>Loading

To load a video to an `MgVideo` all you need to do is pass the path to the video to the object:
```python
mg = musicalgestures.MgVideo('/path/to/source/video.mp4') # mg is now a MgVideo pointing to the video file at /path/to/source/video.mp4
```

## <a name="show"></a>Showing

You can watch your video with calling the `show` method on an `MgVideo`. There are two modes to choose from. The default `'windowed'` mode will open a video player as a separate window. In `'notebook'` mode, the video is embedded into the notebook. Since only .mp4, .webm, and .ogg file formats are compatible with browsers, `show` will automatically convert your video to mp4 if necessary. If you use the `musicalgestures` package in Colab, note that `show` will use notebook mode in any case.

```python
mg = musicalgestures.MgVideo('/path/to/source/video.mp4')
mg.show() # by default mode='windowed', so the video will show up in another window (using FFplay)
mg.show(mode='notebook') # if you are working in a Jupyter notebook, you can view the video embedded in it as well
```

### Referencing results by keys

The `show` method also has an optional `key` parameter. This can be a useful way to reference the result of a process called earlier on a source video (perhaps in a code segment that is not exposed to us). Using `key` also ensures we show the latest (most "up-to-date") result. Consider the following example:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.mp4')
source_video.motionvideo()
source_video.flow.dense()
source_video.show(key='motion') # shows the motion video
source_video.show(key='dense') # shows the dense optical flow video
source_video.motionvideo(thresh=0.15) # here we render a new motion video with a higher threshold filter
source_video.show(key='motion') # shows the _new_ motion video
```

For more information about `show`, visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_show.md#show).

## <a name="info"></a>Info

To adjust or preprocess the video, you might need some technical metadata. Three different types of metadata are available such as the `video`, `audio` and `format` (by default `type='video'`). For example, it is often helpful to get the duration of the video file before trimming it.

```python
source_video = musicalgestures.MgVideo('/path/to/video.avi') # create MgVideo object
source_video.info() # default to all metadata

# Get video metadata
source_video.info('video')
# Get audio metadata
source_video.info('audio')
# Get format metadata
source_video.info('format')
```

### Video compression picture types

In the field of [video compression](https://en.wikipedia.org/wiki/Video_compression) a [video frame](https://en.wikipedia.org/wiki/Video_frame) is compressed using different [algorithms](https://en.wikipedia.org/wiki/Algorithm) with different advantages and disadvantages, centered mainly around amount of [data compression](https://en.wikipedia.org/wiki/Data_compression). These different algorithms for video frames are called picture types or frame types. The three major picture types used in the different video algorithms are I, P, and B. They are different in the following characteristics:

- **I‑frames** are the least compressible but don't require other video frames to decode.
- **P‑frames** can use data from previous frames to decompress and are more compressible than I‑frames.
- **B‑frames** can use both previous and forward frames for data reference to get the highest data compression.

| ![Overview of the structure of the video stream with I/P/B frames.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/ipb.png) |
| :-: |
| <i>Overview of the structure of the video stream with I/P/B frames.<i/>|

It is possible to extract each video frame's [I/P/B](https://en.wikipedia.org/wiki/Video_compression_picture_types) type using the following example. 

```python
source_video = musicalgestures.MgVideo('/path/to/video.avi') # create MgVideo object
source_video.info('frame') # returns a plot showing the IPB frames

# Possible to get only the dataframe
source_video.info('frame', autoshow=False)
```It is often useful to prepare your videos before analysis. Maybe you don't want to work on the entire video, or you want to compensate for a slightly tilted camera, perhaps improve contrast or something else. You can do these right when you load your video in an `MgVideo`.
There are seven types of preprocessing steps (listed in order of execution):

- [`trimming`](#trimming): Trim contents of the video based on `starttime` and `endtime`.
- [`skipping`](#skipping): Skip every n frames, where n is determined by `skip`.
- [`fixing`](#fixing): Specify a fixed target number `frames` to extract from the video. 
- [`rotating`](#rotating): Rotate the video by an angle determined by `rotate`.
- [`contrast/brightness`](#adjusting): Adjust contrast and brightness of the video, where `contrast` and `brightness` are the level of adjustment in percentages (meaning `contrast=0` will not apply any change). both values range from `-100` to `100`.
- [`cropping`](#cropping): Crop frames in video. If `crop='auto'` the module will attempt to find the area of motion, if `crop='manual'` we can draw the cropping rectangle over the first frame.
- [`grayscale`](#grayscale): Convert the video to grayscale with specifying `color=False`. This will also cause all further processes called on the MgVideo to function in grayscale mode.

## <a name="trimming"></a>Trimming
You can trim the duration of the video like this:
```python
# the numbers used for starttime and endtime represent time from the video's timeline in seconds
trimmed = musicalgestures.MgVideo('/path/to/video.avi', starttime=5, endtime=15) # take the video content between the 5th and 15th seconds of the timeline
trimmed.show() # view the result
```

## <a name="skipping"></a>Skipping
In order to save time, skipping every other frame, or more, in the analysis can give you a faster analysis while still getting an idea of the motion. You can for example set this by adding `skip=2`, to skip two frames before including a frame in the analysis, then skipping two again.
```python
shrunken = musicalgestures.MgVideo('/path/to/video.avi', skip=2)
shrunken.show() # view the result
```

## <a name="fixing"></a>Fixing
In order to batch processing long video files, and files of different duration, fixing a fixed target number of frames to extract can give you a faster analysis while still getting an idea of the motion. You can for example set this by adding `frames=1000`, to find the skip-frame number that would result in the total number of output frames equal to that specified in the parameter. It is also possible to extract only the keyframes of the video file by setting the parameter to `frames=-1`. 

```python
fixed = musicalgestures.MgVideo('/path/to/video.avi', frames=1000)
fixed.show() # view the result

# Extracting only keyframes
keyframes = musicalgestures.MgVideo('/path/to/video.avi', frames=-1)
keyframes.show() # view the result
```

## <a name="rotating"></a>Rotating

Sometimes source videos are recorded with a slightly off horizon, or with the camera mounted sideways, therefore it is desirable to rotate the video by a few (or more) degrees. We can do this by simply specifying the angle we want to rotate with for the `rotate` parameter of our MgVideo:
```python
# rotate by 90 degrees
rotated = musicalgestures.MgVideo('/path/to/video.avi', rotate=90)
rotated.show()
# or just a little bit...
rotated_a_bit = musicalgestures.MgVideo('/path/to/video.avi', rotate=5.31)
rotated_a_bit.show()
```

## <a name="adjusting"></a>Adjusting contrast and brightness

During preprocessing you can also add (or remove) some contrast and brightness of your video.
```python
brighter = musicalgestures.MgVideo('/path/to/video.avi', contrast=100, brightness=20) # added +100 contrast and +20 brightness (0 means unchanged)
brighter.show()
```

## <a name="cropping"></a>Cropping

If the video frame has big areas with no motion occurring, a lot of time could be saved if only the area with motion was used in the analysis. One useful tool developed for the pre-analysis is the crop = 'auto' input, which automatically finds the area with significant motion in the input video. The movement occurring has to be above a low threshold, as to not include irrelevant background motion from shadows, dust etc. Another mode is crop = 'manual', where you can manually mark a rectangle around your area of interest.

### Automatic Cropping

```python
auto_cropped = musicalgestures.MgVideo('/path/to/video.avi', crop='auto') # crop to the area of movement (assessed automatically)
auto_cropped.show()
```

### Manual Cropping

```python
manual_cropped = musicalgestures.MgVideo('/path/to/video.avi', crop='manual') # crop manually by selecting the desired area with the mouse and press "c" to crop or "r" to reset the window
manual_cropped.show()
```

## <a name="grayscale"></a>Grayscale mode

At the final preprocessing stage we can also choose to convert the video to grayscale with specifying `color=False` (by default `color=True`). This will not only result in a grayscale version of our source video, but also informs all future processes to work in grayscale mode. The technical benefit of this can be slightly shorter processing times at most processes, since in grayscale mode we process a single color channel per frame (instead of three channels).

```python
gray = musicalgestures.MgVideo('/path/to/video.avi', color=False) # convert to grayscale
gray.show()
```

## Summary of preprocessing modules
As we have seen, we can optionally apply six types of preprocessing to the video we load into our MgVideo, they are (in order of execution):

- trim: Trim contents of the video based on `starttime` and `endtime`.
- skip: Skip every n frames, where n is determined by `skip`.
- rotate: Rotate the video by an angle determined by `rotate`.
- cb: Adjust contrast and brightness of the video, where `contrast` and `brightness` are the level of adjustment in percentages (meaning `contrast=0` will not apply any change). both values range from `-100` to `100`.
- crop: Crop frames in video. If `crop='auto'` the module will attempt to find the area of motion, if `crop='manual'` we can draw the cropping rectangle over the first frame.
- grayscale: Convert the video to grayscale with specifying `color=False`. This will also cause all further processes called on the MgVideo to function in grayscale mode.

## Keep everything
Notice that although we can optionally apply up to four preprocessing modules to our source video, normally we only keep the final result. If you would like to keep the results of all modules, set `keep_all=True`.

```python
preprocessed_video = musicalgestures.MgVideo('/path/to/video.avi', starttime=5, endtime=15, skip=3, rotate=90, contrast=100, brightness=20, crop='auto', color=False, keep_all=True)
```

This will output six new video files:
- *video_trim.avi*
- *video_trim_skip.avi*
- *video_trim_skip_rot.avi*
- *video_trim_skip_rot_cb.avi*
- *video_trim_skip_rot_cb_crop.avi*
- *video_trim_skip_rot_cb_crop_gray.avi*In this chapter you can find all the tools in the MusicalGestures Toolbox to analyze and visualize motion data in your videos. These include:
- [`motion`](#motion): The most frequently used function, generates a *_motion* video, horizontal and vertical motiongrams, and plots about the centroid and quantity of motion found in the video.
    - [`motionvideo`](#motionvideo): A fast shortcut to only render the *_motion* video.
    - [`motiondata`](#motiondata): A shortcut to only output the motion data as a csv file.
    - [`motionplots`](#motionplots): A shortcut to only output the motion plots.
    - [`motiongrams`](#motiongrams): A shortcut to output the motiongrams.
    - [`motionscore`](#motionscore): A shortcut to compute the average VMAF motion score.
    - [`videograms`](#videograms): A shortcut to output the videograms.
    - [`ssm`](#ssm): A shortcut to compute Self-Similarity Matrices (SSMs) of motiongrams or videograms.
- [`subtract`](#subtract): A shortcut to background subtraction in videos.
- [`grid`](#grid): A shortcut to generate frame strip video preview using ffmpeg.
- [`history`](#history): Renders a *_history* video by layering the last n frames on the current frame for each frame in the video.
- [`blend`](#blend): Renders a *_blend* image of all frames in the video.
- [`pose`](#pose): Renders a *_pose* human pose estimation video, and optionally outputs the pose data as a csv file.
- [`flow.sparse`](#flowsparse): Renders a *_sparse* optical flow video.
- [`flow.dense`](#flowdense): Renders a *_dense* optical flow video.
    - [`flow.dense(velocity=True)`](#velocity): Renders a *_dense* optical flow velocity.
- [`blur_faces`](#blur): A shortcut to automatic anonymization of faces in videos.
    - [`blur_faces(draw_heatmap=True)`](#heatmap): An additional parameter to visualize heatmap of face detection.
- [`warp_audiovisual_beats`](#warp): A shortcut to warp audio and visual beats.
    - [`directograms`](#directograms): A shortcut to output the directograms.
    - [`impacts`](#impacts): A shortcut to output the impact envelopes and impact detection.

## The workflow: Classes, methods, results
The above mentioned tools are in fact all class methods of the `MgVideo` class. The usual workflow with MGT is to
1. Load a video into an `MgVideo` (and optionally applying some preprocessing)
2. Apply an analysis/visualization process on the video by called some method on the `MgVideo` (as in `my_mg_object.some_process()`)
3. Use the results of the process (view the rendered video or image, plot the analysis, reuse result in another process)

## <a name="motion"></a>Motion analysis

By calling the `motion` method, we will generate a number of files from the input video, in the same location as the source file.

These include:
- *<input_filename>_motion.avi*: The motion video that is used as the source for the rest of the analysis.
- *<input_filename>_mgx.png*: A horizontal motiongram.
- *<input_filename>_mgy.png*: A vertical motiongram.
- *<input_filename>_motionplot.png*: An image file with plots of the desired motion analysis
- *<input_filename>_motiondata.csv*: A csv file containing the desired motion analysis for each frame in the video

To render a motion analysis using `musicalgestures` consider the following:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi') # load the video
motion = source_video.motion() # renders all motion analyses

# You can also render specific motion analysis
motion_aom = source_video.motion(motion_analysis='aom') # renders only area of motion.
```

For more information about `motion` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_motionvideo.md#mg_motion).

### <a name="motionvideo"></a>Motion Video

The video output of `motion` is meant to separate the movement from a static background. It is based on a widespread video analysis technique called "frame difference". Here we create a motion image by calculating the absolute pixel difference between subsequent frames in the video file:

| ![A *motion image* is created by subtracting subsequent frames in a video file (Frame(2) - Frame(1)).](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/motion-image_640.jpg) |
| :-: |
| <i>A motion image is created by subtracting subsequent frames in a video file: <br/>frame(motion) = \| frame(t<sub>1</sub>) - frame(t<sub>0</sub>) \| <i/>|

The result is an image where only the pixels that have changed between the frames are displayed. This can be interesting in itself, but motion images are also the starting point for many other video visualization and analysis techniques.

A motion video is a series of motion images, showing only the motion happening between the two last frames in the original video file.

To render a motion video using `musicalgestures` consider the following:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi') # load the video
motion_video = source_video.motion() # process the video
motion_video.show() # view the result
source_video.show(key='motion') # another way to view the result, since the rendered motion video is now also referenced at the source `MgVideo`
```

By default the `motion` method also generates horizontal and vertical motiongrams, a motion plot, and a text file with the analyzed motion data. If you want to skip everything else and *just* want the video you can use the `motionvideo` shortcut:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
motion_video = source_video.motionvideo() # only renders the video (faster!)
```

For more information about `motionvideo` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_motionvideo.md#mg_motionvideo).

### <a name="motiondata"></a>Motion Data

The `motion` function can also generate a text file containing time, quantity of motion, centroid of motion and area of motion for every frame in the source video. An example output would be something like this:

| Time	| Qom	| ComX	| ComY | AomX1 | AomY1 | AomX2 | AomY2 |
| :-:| :-:| :-:| :-:| :-:| :-:| :-:| :-:|
| 0	| 10    | 0.42297297297297315	| 0.5036290322580644  | 0.3938223938223938  | 0.5241935483870968 | 0.42857142857142855 | 0.5604838709677419 |
| 40	| 6     | 0.4182754182754183	| 0.34375             | 0.4015444015444015  | 0.6391129032258065 | 0.4362934362934363  | 0.6754032258064516 |
| 80	| 0     | 0.0           	| 1.0                 | 0.4015444015444015  | 0.6391129032258065 | 0.4362934362934363  | 0.6754032258064516 |
| 120	| 4	| 0.4276061776061776	| 0.464717741935484   | 0.4111969111969112  | 0.5181451612903226 | 0.44594594594594594 | 0.5544354838709677 |
| 160	| 0     | 0.0           	| 1.0                 | 0.4111969111969112  | 0.5181451612903226 | 0.44594594594594594 | 0.5544354838709677 |
| 200	| 31    | 0.44663096275999503	| 0.04090790842872012 | 0.42857142857142855 | 0.9395161290322581 | 0.4671814671814672  | 0.9818548387096774 |

In this table every row corresponds to a frame in the video. The first column shows the time in milliseconds (in the above example you can deduce that the video FPS is 30 since 6 frames have been processed in 200 ms). The second column contains the quantity of motion (QoM), which is the sum of active pixels in the image. The two next columns include the x and y values for the centroid of motion and the four last columns include the coordinates (x1, y1, x2, y2) of the bounding rectangle delimiting the area of motion (AoM). This data is also exported in a [plot format](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#motion-plots).

The broad field of computer vision is concerned with extracting useful information from video recordings. Some basic motion features that are commonly used in music research are derived directly from the motion image. Since the motion image only shows pixels that have changed between the two last frames in a video sequence, the sum of all these individual pixels' values will give an estimate of the QoM. Calculating the QoM for each frame will give a numeric series that can be plotted and used as an indicator of the activity.

| ![A plot of the quantity of motion for a 5-minute long dance sequence. The grey line is a plot of the tracked data, and the black line is a filtered version of the same data set.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/quantity-of-motion_640.jpg) |
| :-: |
| *A plot of the quantity of motion for a 5-minute long dance sequence.<br/>The grey line is a plot of the tracked data, and the black line is a filtered version of the same data set.* |

The centroid of motion (CoM) and area of motion (AoM) are other basic features that can easily be extracted from a motion image. The CoM and AoM features can be used to illustrate where in an image the motion occurs and the spatial displacement of motion over time.

|![Illustrations of the area and centroid of body and motion.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/centroid-of-motion_640.jpg)|
|:-:|
|*Illustrations of the area and centroid of body and motion.*|

By default the `motion` method also generates a csv file with the motion data, alongside the motion video, motiongrams and the motion plot. To *only* render the motion data use the `motiondata` shortcut.
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
motiondata = source_video.motiondata() # this renders only the motion data for all motion analyses

# You can also render specific motion data
motion_aom = source_video.motiondata(motion_analysis='aom') # renders only area of motion.
```

For more information about `motiondata` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_motionvideo.md#mg_motiondata).

### <a name="motionplots"></a>Motion Plots

Motion plots are the plotted [motion data](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#motion-data) (centroid, area and quantity of motion).

| ![A motion plot](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/motion_plots.png) |
| :-: |
| *A motion plot* |

As the motiongrams and motion data, by default the plots are also rendered alongside the motion video when the `motion` method is called. The shortcut to *only* get the motion plots is `motionplots`. The motion plots can also be rendered together with [`audio descriptors=True`](https://github.com/fourMs/MGT-python/wiki/5-%E2%80%90-Audio%E2%80%90based-Processes#descriptors) in order to see possible correlations in the data.

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
motionplots = source_video.motionplots() # this renders only the motion plots (returns an MgImage)
# You can also render specific motion plot
motion_aom = source_video.motionplots(motion_analysis='aom') # renders only area of motion.

# View it
motionplots.show() # directly from variable
source_video.show(key='plot') # or from source MgVideo

# view motion plots together with audio descriptors
motionplots = source_video.motionplots(audio_descriptors=True)
```

For more information about `motionplots` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_motionvideo.md#mg_motionplots).

### <a name="motiongrams"></a>Motiongrams

While a motion history image may reveal information about a motion sequence's spatial aspects over a fairly short period of time, it is possible to use a motiongram to display longer sequences. This display is created by plotting the normalized mean values of the rows of a series of motion images. The motiongram makes it possible to see both the location and quantity of motion of a video sequence over time and is thus an efficient way of visualizing longer motion sequences.

| ![Sketch of the calculation of a motiongram.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/motiongram_640.jpg) |
| :-: |
| *Sketch of the calculation of a motiongram.* |

A motiongram is only a reduced display of a series of motion images, with no analysis being done. It might help to think of the motiongram as a display of a collapsed series of pictures, or “stripes,” where each “stripe” summarizes a whole motion image's content.

Dependent on the video file's frame rate, motiongrams can be created from recordings as short as a few seconds to several hours. Short recordings can follow detailed parts of a body, particularly if there are relevant colors in the image. In contrast, motiongrams of longer recordings will mainly reveal larger sections of motion. Motiongrams work well together with audio spectrograms and other types of temporal displays such as graphs of motion or sound features.

By default the `motion` method also generates both horizontal and vertical motiongrams.

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
source_video.motion() # this renders the motiongrams as well
source_video.show(key='mgx') # show horizontal motiongram
source_video.show(key='mgy') # show vertical motiongram
```

There is also a shortcut to *only* render the motiongrams.
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
motiongrams = source_video.motiongrams() # this renders only the motiongrams
motiongrams.show() # show both motiongrams
motiongrams[0].show() # show horizontal motiongram
motiongrams[1].show() # show vertical motiongram
```

For more information about `motiongrams` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_motionvideo.md#mg_motiongrams).

## <a name="motionscore"></a>Motion score

Obtain the average Video Multimethod Assessment Fusion ([VMAF](https://en.wikipedia.org/wiki/Video_Multimethod_Assessment_Fusion#:~:text=Video%20Multimethod%20Assessment%20Fusion%20(VMAF,University%20of%20Texas%20at%20Austin.))) motion score of a video.

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
score = source_video.motionscore() # computes average VMAF motion score
```

## <a name="videograms"></a>Videograms

Videograms are based on the same technique as [motiongrams](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#motiongrams) except that the process is called on the *source video* instead of the motion video. Thus videograms do *not* remove the static (non-moving) parts of the video frames. In many cases videograms can be equally informative as motiongrams, and can offer a useful complementary image that shows a more complete overview of the whole scene.

|![A motiongram.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/pianist_mgy.png)|
|:-:|
|![A videogram.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/pianist_vgy.png)|
|*Horizontal motiongram (upper) and videogram (lower) of the same video*|

To create them use the `videograms` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
videograms = source_video.videograms() # returns an MgList with the videograms as MgImages
# view results
videograms.show() # view both videograms
videograms[0].show() # view horizontal videogram
videograms[1].show() # view vertical videogram
# or get them from the source MgVideo
source_video.show(key='mgx') # view horizontal videogram
source_video.show(key='mgy') # view vertical videogram
```

For more information about `videograms` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_videograms.md#videograms_ffmpeg).

### <a name="ssm"></a>Self-Similarity Matrix (SSM)

In order to look for motion periodicities, it is possible to compute [Self-Similarity Matrices](https://en.wikipedia.org/wiki/Self-similarity_matrix) (SSMs) of `motiongrams` by converting the input signal into a suitable feature sequence and comparing each element of the feature sequence with all other elements of the sequence. 

SSMs can also be computed on other input features such as the `videograms`, `spectrogram`, `chromagram` or `tempogram`. More information [here](https://github.com/fourMs/MGT-python/wiki/5-%E2%80%90-Audio%E2%80%90based-Processes#ssm).

| ![Self-Similarity Matrix of a horizontal motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/motion_ssm.png) |
| :-: |
| *Self-Similarity Matrix of a horizontal motiongram* |

To create them use the `ssm` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
motionssm = source_video.ssm(features='motiongrams') # returns an MgList with the motion SSMs as MgImages
# view results
motionssm.show() # view both SSMs
motionssm[0].show() # view horizontal motiongram SSM
motionssm[1].show() # view vertical motiongram SSM
# or get them from the source MgVideo
source_video.show(key='ssm') # view both SSMs

# possible to change colormap and normalization for better visualizations
motionssm = source_video.ssm(features='motiongrams', cmap='viridis', norm=2)
```
For more information about `ssm` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_ssm.md#mg_ssm).

## <a name="subtract"></a>Background Subtraction

The `subtract` function is simple way of doing background subtraction based on a static image. This uses a video file and an image (.png) and subtract the image for each video frame. The background image can be a still from a video recording (e.g. in the beginning) but if not available, the function can create a background image based on the average image of all the frames contained in the video. The main point is to get a "clean" foreground video useful for further analyses.

|![Background subtraction.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/subtracted.gif)|
|:-:|
|*Background subtraction of a video*|

To subtract background use the `subtract` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
subtraction = source_video.subtract() # returns an MgVideo with background subtracted on the average of all video frames
# possible to add a background image and to choose a background color (hex value)
subtraction = source_video.subtract(bg_img='/path/to/source/image.png', bg_color='#ffffff')
# possible to set the background subtraction threshold by adjusting the `curves` parameter (range between 0 and 1)
subtraction = source_video.subtract(bg_img='/path/to/source/image.png', curves=0.3)

# view results
subtraction.show() # view background subtraction
# or get them from the source MgVideo
source_video.show(key='subtract') 
```

For more information about `subtract` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_subtract.md#mg_subtract).

## <a name="grid"></a>Grid-based video preview

The `grid` function is a useful tool to generate frame strip video preview based on the number of frames in the video using ffmpeg. Several grid parameters can be adjusted such as the frame height, the number of columns and rows, and the padding and margin. 

| ![Grid-based video preview](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/videogrid_example.png) |
| :-: |
| *Grid-based video preview* |

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
video_grid = source_video.grid(height=300, rows=3, cols=3) # returns an MgImage with the frame strip video preview
# view result
video_grid.show() # either like this
video_grid.show(mode='notebook') # or like this (in a jupyter notebook)

# Possible to return grid as a numpy array, no files will be created
video_grid = video.grid(height=300, rows=3, cols=3, return_array=True) 
```

For more information about `grid` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_grid.md#grid).

## <a name="history"></a>History

With the `history` method you can create video delay: the last n frames overlaid on top of the current one. You can optionally set the `history_length` parameter to the number of past frames you want to see on the current frame (ie. the length of the delay).

| ![History video with overlaying frames](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/history_example.png) |
| :-: |
| *History video with overlaying frames* |

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
history = source_video.history(history_length=20) # returns an MgVideo with the history video
# view result
history.show() # either like this
source_video.show(key='history') # or like this (referenced from source MgVideo)
```

For more information about `history` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_history.md#history_ffmpeg).

### Motion History

To expressively visualize the trajectory of a moving content in a video, you can apply the history process on a motion video. You can do this by chaining `motionvideo` into `history`. (More about chaining [here](https://github.com/fourMs/MGT-python/wiki/8-%E2%80%90-Chaining).)

| <img src="https://github.com/fourMs/MGT-python/blob/master/wiki_pics/motionhistory_back_and_forth.gif" alt="motion history" width="500">  |
| :-: |
| *Motion history* |

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
motionhistory = source_video.motionvideo().history() # chaining motionvideo into history
# view result
motionhistory.show() # either like this
source_video.show(key='motionhistory') # or like this (referenced from source MgVideo)
```

## <a name="blend"></a>Blend

Blend two video frames into each other. You can for example blend the content of a video by showing the average of all frames in a single image.
More information of the blend's component modes possibilities can be found on the [FFmpeg documentation](https://ffmpeg.org/ffmpeg-filters.html#blend-1).

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
# Averaging all frames of a video can sometimes be much faster using only keyframes
source_video = musicalgestures.MgVideo('/path/to/source/video.avi', frames=-1)

average = source_video.blend(component_mode='average') # average image (returns an MgImage)
# view result
average.show() # either like this
source_video.show(key='blend') # or like this (referenced from source MgVideo)

# Also possible to blend lighten or darken frames
lighten = source_video.blend(component_mode='lighten') # lighten image (returns an MgImage)
# view result
lighten.show() 
darken = source_video.blend(component_mode='darken') # darken image (returns an MgImage)
# view result
darken.show() 
```

For more information about `blend` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_blend.md#mg_blend_image).

### Motion Average

Motion average is - like motion history - is a combination: a `motionvideo` [chained](https://github.com/fourMs/MGT-python/wiki/8-%E2%80%90-Chaining) into an average image `blend`. It is often useful to compare average images to motion average images of the same source, just like in the case of [videograms](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#videograms) and [motiongrams](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#motiongrams).

|<img src="https://github.com/fourMs/MGT-python/blob/master/wiki_pics/average_example.png" alt="an average image" width="600">|
|:-:|
|<img src="https://github.com/fourMs/MGT-python/blob/master/wiki_pics/motion_average_example.png" alt="a motion average image" width="600">|
|*An average image (upper) and a motion average image (lower) of the same video*|

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
motion_average = source_video.motionvideo().blend(component_mode='average') # motionvideo chained into an average image
motion_average.show() # view result
```

## <a name="pose"></a>Pose

This module uses a more advanced type of computer vision, that involves a deep neural network trained by a huge dataset of images of people (courtesy of [OpenPose](https://github.com/CMU-Perceptual-Computing-Lab/openpose)!) and tries to estimate their skeleton by tracking a set of "keypoints", which are joints on the body - for example "Head", "Left Shoulder", "Right Knee", etc. After the module runs you can take a look at the *_pose.csv* dataset, that contains the normalized XY pixel coordinates of each keypoint, and you can visualize the result with drawing a skeleton overlay over your video. You can choose from three trained models: the BODY_25 model, the MPI, and the COCO models. The module also supports GPU-acceleration, so if you have compiled openCV with CuDNN support, you can make the - otherwise rather slow - inference process run over 10 times faster!

| <img src="https://github.com/fourMs/MGT-python/blob/master/wiki_pics/pose_example.png" alt="pose estimation" width="500">  |
| :-: |
| *Pose estimation* |

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
pose = source_video.pose(downsampling_factor=1, threshold=0.05, model='coco', device='gpu')
# view result
pose.show() # either like this
source_video.show(key='pose') # or like this (referenced from source MgVideo)
```

### The models

Since both models are quite large (~200MB each) they do not "ship" with the musicalgestures package, but we do include some convenience bash/batch scripts do download them on the fly if you need them. If the `pose` module cannot find the model you asked for it will offer you to download it.

### Downsampling

Running inference on large neural networks to process every pixel of every frame of your video is quite a costly operation. There is a trick however to reduce the load and this is downsampling your input image. Often times a large part of the frame is redundant and the posture of the person in the video can easily be understood on a lower resolution image as well. Downsampling can greatly speed up `pose`, but of course it can also make its estimation less accurate if overused. The default value we use in `pose` is `downsampling_factor=4` which produces a video with one-fourth of its original resolution before feeding it to the network.

### Confidence threshold

The networks are not always equally confident about their guesses. Sometimes (especially with heavy downsampling) they can identify other objects in your scene as either of the keypoints of the human body we wish to track. Filtering out inconfident guesses can remove a lot of noise from the prediction. `pose` has a normalized `threshold` parameter that is set to `0.1`. This means the network has to be at least 10% sure about its guess for us to take that prediction into account.

### Pose Data

I `save_data=True` (which is the default option), then `pose` will also render a data file (csv by default) that contains times (in milliseconds) and normalized X and Y coordinates of all recognized keypoints. It will look something like this:

|Time|Nose X           |Nose Y           |Neck X           |Neck Y           |Right Shoulder X |Right Shoulder Y |Right Elbow X    |Right Elbow Y    |Right Wrist X    |Right Wrist Y    |Left Shoulder X  |Left Shoulder Y  |Left Elbow X     |Left Elbow Y     |Left Wrist X     |Left Wrist Y     |Right Hip X      |Right Hip Y      |Right Knee X     |Right Knee Y     |Right Ankle X    |Right Ankle Y    |Left Hip X       |Left Hip Y       |Left Knee X      |Left Knee Y      |Left Ankle X     |Left Ankle Y     |Right Eye X      |Right Eye Y      |Left Eye X       |Left Eye Y       |Right Ear X      |Right Ear Y      |Left Ear X       |Left Ear Y       |
|----|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|-----------------|
|0   |0.516666666666667|0.37037037037037 |0.508333333333333|0.42962962962963 |0.4875           |0.422222222222222|0.466666666666667|0.474074074074074|0.45             |0.466666666666667|0.533333333333333|0.42962962962963 |0.566666666666667|0.444444444444444|0.583333333333333|0.451851851851852|0.495833333333333|0.540740740740741|0.504166666666667|0.674074074074074|0.520833333333333|0.814814814814815|0.525            |0.540740740740741|0                |0                |0.520833333333333|0.814814814814815|0.508333333333333|0.362962962962963|0.520833333333333|0.362962962962963|0.5              |0.37037037037037 |0.525            |0.377777777777778|
|17  |0.516666666666667|0.37037037037037 |0.5125           |0.422222222222222|0.4875           |0.422222222222222|0.470833333333333|0.481481481481481|0.454166666666667|0.466666666666667|0.533333333333333|0.422222222222222|0.570833333333333|0.444444444444444|0.583333333333333|0.459259259259259|0.495833333333333|0.540740740740741|0                |0                |0.520833333333333|0.807407407407407|0.520833333333333|0.540740740740741|0.529166666666667|0.62962962962963 |0.520833333333333|0.814814814814815|0.508333333333333|0.362962962962963|0.520833333333333|0.362962962962963|0.5              |0.37037037037037 |0.525            |0.37037037037037 |
|34  |0.516666666666667|0.37037037037037 |0.5125           |0.422222222222222|0.4875           |0.42962962962963 |0.475            |0.481481481481481|0.458333333333333|0.466666666666667|0.533333333333333|0.422222222222222|0.575            |0.444444444444444|0.558333333333333|0.444444444444444|0.495833333333333|0.540740740740741|0.5              |0.674074074074074|0                |0                |0.520833333333333|0.540740740740741|0.533333333333333|0.644444444444444|0.516666666666667|0.822222222222222|0.508333333333333|0.362962962962963|0.520833333333333|0.362962962962963|0.5              |0.37037037037037 |0.525            |0.37037037037037 |
|51  |0.516666666666667|0.37037037037037 |0.5125           |0.422222222222222|0.491666666666667|0.42962962962963 |0.479166666666667|0.488888888888889|0.4625           |0.474074074074074|0.5375           |0.422222222222222|0.570833333333333|0.437037037037037|0                |0                |0.491666666666667|0.548148148148148|0.495833333333333|0.659259259259259|0                |0                |0.520833333333333|0.555555555555556|0                |0                |0.520833333333333|0.807407407407407|0.508333333333333|0.355555555555556|0.520833333333333|0.362962962962963|0.5              |0.37037037037037 |0.525            |0.37037037037037 |
|68  |0.5125           |0.37037037037037 |0.5125           |0.422222222222222|0.491666666666667|0.42962962962963 |0.483333333333333|0.496296296296296|0.4625           |0.474074074074074|0.5375           |0.414814814814815|0.566666666666667|0.444444444444444|0                |0                |0.491666666666667|0.548148148148148|0.5              |0.659259259259259|0                |0                |0.520833333333333|0.548148148148148|0.529166666666667|0.659259259259259|0.516666666666667|0.807407407407407|0.508333333333333|0.355555555555556|0.520833333333333|0.362962962962963|0.5              |0.37037037037037 |0.525            |0.37037037037037 |
|85  |0.5125           |0.362962962962963|0.5125           |0.422222222222222|0.495833333333333|0.42962962962963 |0.4875           |0.496296296296296|0.466666666666667|0.481481481481481|0.533333333333333|0.414814814814815|0.558333333333333|0.444444444444444|0.529166666666667|0.437037037037037|0.491666666666667|0.540740740740741|0                |0                |0.516666666666667|0.807407407407407|0.520833333333333|0.540740740740741|0                |0                |0                |0                |0.508333333333333|0.355555555555556|0.516666666666667|0.355555555555556|0.5              |0.37037037037037 |0.525            |0.37037037037037 |            

Bear in mind that the list of keypoints depends on the model you use (currently: MPI or COCO). If a point's confidence fell under the defined `threshold` on any given frame, its normalized coordinates will be (0, 0).

For more info about `pose` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_pose.md#pose).

## Optical Flow

It is also possible to track the direction certain points - or all points - move in a video, this is called [optical flow](https://en.wikipedia.org/wiki/Optical_flow).

### <a name="flowsparse"></a>Sparse Optical Flow

Sparse optical flow attempts to track a small (sparse) set of points. In `musicalgestures` the `flow.sparse` method will additionally visualize the tracking with an overlay of dots and lines drawing the trajectory of the chosen points as they move in the video.

| ![Sparse optical flow](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/flow_sparse_example.png) |
| :-: |
| *Sparse optical flow* |

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
flow_sparse = source_video.flow.sparse() # sparse optical flow
# view result
flow_sparse.show() # either like this
source_video.show(key='sparse') # or like this (referenced from source MgVideo)
```

Note that sparse optical flow usually works well with slow and continuous movements, where the points to be tracked are not occluded by other objects throughout the course of motion.

For more information about `flow.sparse` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_flow.md#flowsparse).

### <a name="flowdense"></a>Dense Optical Flow

Where spare optical flow becomes less reliable, *dense optical flow* often yields more robust results. In dense optical flow the analysis attempts to track the movement of each pixel (or more precisely groups of pixels), color-coding them with a unique color for each unique direction.

| <img src="https://github.com/fourMs/MGT-python/blob/master/wiki_pics/flow_dense_example.gif" alt="dense optical flow" width="500">  |
| :-: |
| *Dense optical flow* |

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
flow_dense = source_video.flow.dense() # dense optical flow
# view result
flow_dense.show() # either like this
source_video.show(key='dense') # or like this (referenced from source MgVideo)
```

Sparse optical flow can get confused by too fast movement (ie. too big distance between the locations of a tracked point between two consecutive frames), so it is typically advised not to have a too high `skip` value in the preprocessing stage for it to work properly.
Dense optical flow on the other hand has issues with very slow movement, which sometimes gets below the threshold of what is considered 'a movement' resulting in a blinking video, where the more-or-less idle moments are rendered completely black. If your source video contains such moments, you can try setting `skip_empty=True`, which will discard all the (completely) black frames, eliminating the blinking. 

For more information about `flow.dense` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_flow.md#flowdense).

### <a name="velocity"></a>Dense Optical Flow Velocity

Kinematic complexity might be quantified as the number of alternations between movement accelerations and decelerations, a measure also referred to as motion smoothness ([Balasubramanian et al., 2015](https://www.sciencedirect.com/science/article/pii/S0010027720302651#bb0010)). Using dense optical flow it is possible to compute the number of velocity peaks per meter (NoP) as an index of motion smoothness velocity. Moreover, velocity can be useful to calculate acceleration of motion as the rate of change of the velocity, as well as entropy of acceleration (also known as [motion entropy](https://www.sciencedirect.com/science/article/pii/S0010027720302651#bb0095)).

|![Dense optical flow velocity](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/velocity.png)|
| :-: |
|*Dense optical flow velocity*|

Finding precise angle of view to compute optical flow velocity can be calculated from the camera’s effective focal length. Here is [more information](https://www.drewsilcock.co.uk/meters-per-pixel) on how to calculate it. 

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
velocity = source_video.flow.dense(velocity=True) # dense optical flow velocity
# To get accurate velocity measurements 
# It is possible to enter distance (meters) to image (focal length) and angle of view (degrees)
velocity_per_meters = source_video.flow.dense(velocity=True, distance=3.5, angle_of_view=80) 

# Also possible to retrieve velocity arrays
xvel = velocity.data['xvel'] # velocity x-axis
yvel = velocity.data['yvel'] # velocity y-axis
# Or to plot the results
velocity.figure
```
For more information about `velocity` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_flow.md#flowdense)

## <a name="blur"></a>Blur Faces

The `blur_faces` function is a useful tool to create an automatic anonymization of faces in videos. The included face detection system is based on CenterFace ([code](https://github.com/Star-Clouds/centerface), [paper](https://arxiv.org/abs/1911.03599)), a deep neural network optimized for fast but reliable detection of human faces in photos. The network was trained on the [WIDER FACE](http://shuoyang1213.me/WIDERFACE/) dataset, which contains annotated photos showing faces in a wide variety of scales, poses and occlusions.

Although the face detector is originally intended to be used for normal 2D images, `blur_faces` can also be used to detect faces in video data by analyzing each video frame independently. This works by first detecting all human faces in each video frame and then applying an anonymization filter (blurring, black rectangles or images) on each detected face region.

Credits: `centerface.onnx` (original) and `centerface.py` are based on [github.com/Star-Clouds/centerface](https://github.com/Star-Clouds/centerface) (revision [8c39a49](https://github.com/Star-Clouds/CenterFace/tree/8c39a497afb78fb2c064eb84bf010c273bb7d3ce)), released under [MIT license](https://github.com/Star-Clouds/CenterFace/blob/36afed/LICENSE).

|![Blur faces.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/blur_faces.gif)|
|:-:|
|*Blurring faces with a strong gaussian blurring filter type in ellipse mode.*|

To create them use the `blur_faces` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
blur = source_video.blur_faces() # returns an MgVideo with anonymization of faces in videos
# view result
blur.show() # either like this
source_video.show(key='blur') # or like this (referenced from source MgVideo)

# possible to mask faces using an image
source_image = '/path/to/source/image.jpg'
source_video.blur_faces(mask='image', mask_image=source_image)

# possible to save the scaled coordinates of the face mask (time (ms), x1, y1, x2, y2) for each frame with their respective timestamps
blur = source_video.blur_faces(save_data=True, data_format='csv') # file formats available: csv, tsv and txt
```
For more information about `blur_faces` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_blurfaces.md#mg_blurfaces)

### <a name="heatmap"></a><b>Heatmap of face detection</b> 

Furthermore, it is also possible to use the `blur_faces` function for rendering heatmap of face detection. This is done by converting the centroid of each detected faces in each video frame and converting the data to a heatmap visualization. Moreover, smoothness and pixel resolution of the heatmap image can be adjusted with the parameters `neighbours` and `resolution`. 

|![Heatmap of face detection](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/heatmap_faces.png)|
|:-:|
|*Heatmap visualization of the centroid of detected faces.*|

To create heatmap of face detection, set the parameter `draw_heatmap` to `True`:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
blur = source_video.blur_faces(draw_heatmap=True, neighbours=128, resolution=500, save_data=False) # returns an MgImage with heatmap of face detection
# view result
blur.show()
```
For more information about `draw_heatmap` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_blurfaces.md#mg_blurfaces).

## <a name="warp"></a>Warp audio and visual beats

In order to warp audio beats with visual beats, visual beats are extracted by computing a [directogram](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#directograms) which factors the magnitude of motion in the video into different angles. This allows to identify patterns of motion that can be shifted in time to control visual rhythm.  As mentioned by Abe Davis on his paper on [Visual Rhythm and Beats](http://www.abedavis.com/files/papers/VisualRhythm_Davis18.pdf), visual beats can be temporally aligned with audio beats, and create the appearance of dance. The relationship between audio and visual beats provides a starting point from which it is possible to derive visual analogues for other rhythmic concepts, including onset strength and tempo. 

|![A warp curve.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/warp_curve.png)|
|:-:|
|*Warp curve of audio and visual beats (source: [Visual Rhythm and Beats](http://www.abedavis.com/files/papers/VisualRhythm_Davis18.pdf))*|

To warp audio and visual beats use the `warp_audiovisual_beats` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
source_audio = '/path/to/source/audio.wav'
warp = source_video.warp_audiovisual_beats(source_audio) # returns an MgVideo with audio and visual beats warped
# view result
warp.show() # either like this
source_video.show(key='warp') # or like this (referenced from source MgVideo)

# possible to compute and embed directogram separately
directogram = source_video.directograms()
source_video.warp_audiovisual_beats(audio_file, data=directogram.data['directogram'])
```
For more information about `warp_audiovisual_beats` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_warp.md#mg_warp_audiovisual_beats)

### <a name="directograms"></a>Directograms

Directograms are useful to factor motion into different angles allowing to calculate per-direction deceleration as an analogue for spectral flux. As an example, directograms can be compared to spectrograms with the angles replacing the frequencies, and the magnitude of motion replacing the frequency strength. As mentioned by Abe Davis on his paper on [Visual Rhythm and Beats](http://www.abedavis.com/files/papers/VisualRhythm_Davis18.pdf), each column of a directogram is computed as the weighted histogram of angles for the [optical flow](https://en.wikipedia.org/wiki/Optical_flow) field of an input frame. 

|![A directogram.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/directogram.png)|
| :-: |
|*Directogram with binary filter type*|

To create them use the `directograms` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
directograms = source_video.directograms() # returns an MgFigure with the directogram as figure
# access directogram data
directograms.data['directogram']
# view results
directograms.show() # view directograms
```
For more information about `directograms` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_directograms.md#mg_directograms)

### <a name="impacts"></a>Impacts (envelopes and detection)

Impacts or impact envelopes are visual analogue for an audio onset envelope. They are computed by summing over positive magnitudes of a [directogram](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#directograms) to compute deceleration, by applying a median filter to account for duplicated frames and removing outliers that may indicate transitions. To detect discrete impacts, we can calculate the local mean and local maxima using two short windows (0.1 and 0.15-second window) in order to define impacts as local maxima that are above their local mean by at least 10% of the envelope's global maximum.

|![An impact envelope.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/impact_envelopes.png)|
|:-:|
|![An impact detection.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/impact_detection.png)|
|*Impact envelopes and impact detection with adaptative gaussian-weighted filter type*|

To create them use the `impacts` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
impact_envelopes = source_video.impacts(detection=False) # returns an MgFigure with the impact envelopes
impact_detection = source_video.impacts(detection=True, local_mean=0.1, local_maxima=0.15) # returns an MgFigure with the impact detection based on local mean and maxima
# access impacts envelope data
impact_envelopes.data['impact envelopes']
# view results
impact_envelopes.show() # view impact envelopes
impact_detection.show() # view impact envelopes with impact detection
```
For more information about `impacts` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_impacts.md#mg_impacts).The Musical Gestures Toolbox offers several tools to analyze the audio track of videos or audio files. These are implemented both as class methods for `MgVideo` and `MgAudio`. At their core they use the `librosa` package for audio analysis and the `matplotlib` package for showing the analysis as figures, which you can also save as images (*.png* files). In order to make working with these figures simpler and more flexible we use our own `MgFigure` class as a data structure. To find out how you can combine several `MgFigure`-s visit [Figures, Images, Lists](https://github.com/fourMs/MGT-python/wiki/6-%E2%80%90-Figures,-Images,-Lists).

- [`waveform`](#waveform): A shortcut to plot a waveform.
    - [`waveform(colored=True)`](#colored): An additional parameter to render a colored waveform (freesound-style)
- [`spectrogram`](#spectrogram): A shortcut to plot a mel spectrogram.
- [`tempogram`](#tempogram): A shortcut to plot a tempogram.
- [`hpss`](#hpss): A shortcut to compute Harmonic Percussive Source Separation (HPSS)
- [`ssm`](#ssm): A shortcut to compute Self-Similarity Matrices (SSMs)
- [`descriptors`](#descriptors): A shortcut to plot a collection of audio descriptors.

## <a name="waveform"></a>Waveform

A [waveform](https://en.wikipedia.org/wiki/Waveform) is a plot of audio samples (y axis) against time (x axis). It can provide a basic description of the audio content.

| ![A waveform](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/pianist_waveform.png) |
| :-: |
| *A waveform* |

Here is how you can use the `audio.waveform` *method* of `MgVideo`:

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi') # load video in MgVideo
waveform = source_video.audio.waveform() # returns an MgFigure

# Possible to plot raw content
waveform = source_video.audio.waveform(raw=True)
```

There is also the possibility to use the `waveform` method directly with the `MgAudio` class. Since it does not require an `MgVideo` (which in turn requires video files), you can use this to work with audio files as well.

```python
source_audio = musicalgestures.MgAudio('/path/to/source/audio.mp3') # load audio in MgAudio
waveform = source_audio.waveform() # returns an MgFigure

# Possible to plot raw content
waveform = source_audio.waveform(raw=True)
```

For more information about `waveform` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_audio.md#mgaudiowaveform).

## <a name="colored"></a>Colored waveform

Additionally, it is possible to set the parameter `colored=True` to render a colored waveform based on the method used in [freesound.org](freesound.org). For this purpose, amplitude envelope is computed with color representing spectral centroid. 

| ![A colored waveform](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/colored_waveform.png) |
| :-: |
| *A colored waveform* |

Here is how you can use the `audio.waveform(colored=True)` *method* of `MgAudio`:

```python
source_audio = musicalgestures.MgAudio('/path/to/source/audio.mp3') # load audio in MgAudio
colored_waveform = source_audio.waveform(colored=True) # returns an MgFigure

# Possible to change the color map using all colormaps included in the matplotlib colormap reference
# https://matplotlib.org/stable/gallery/color/colormap_reference.html
colored_waveform = source_audio.waveform(colored=True, cmap='jet')
```
For more information about `waveform(colored=True)` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_audio.md#mgaudiowaveform).

## <a name="spectrogram"></a>Spectrogram

A [spectrogram](https://en.wikipedia.org/wiki/Spectrogram) is a plot of frequency spectrum (y axis) against time (x axis). It can provide a much more descriptive representation of audio content than a waveform (which is in a way the sum of all frequencies with respect to their phases). 

| ![A spectrogram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/pianist_spectrogram.png) |
| :-: |
| *A spectrogram* |

Here is how you can use the `audio.spectrogram` *method* of `MgVideo`:

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi') # load video in MgVideo
spectrogram = source_video.audio.spectrogram() # returns an MgFigure

# Possible to plot raw content
spectrogram = source_video.audio.spectrogram(raw=True)
```

There is also the possibility to use the `spectrogram` method directly with the `MgAudio` class. Since it does not require an `MgVideo` (which in turn requires video files), you can use this to work with audio files as well.

```python
source_audio = musicalgestures.MgAudio('/path/to/source/audio.mp3') # load audio in MgAudio
spectrogram = source_audio.spectrogram() # returns an MgFigure

# Possible to plot raw content
spectrogram = source_audio.spectrogram(raw=True)
```

For more information about `spectrogram` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_audio.md#mgaudiospectrogram).

## <a name="tempogram"></a>Tempogram

Tempograms attempt to use the same technique (called [Fast Fourier Transform](https://en.wikipedia.org/wiki/Fast_Fourier_transform)) as spectrograms to estimate musical tempo of the audio. In `tempogram` we analyze the onsets and their strengths throughout the audio track, and then estimate the global tempo based on those.

| ![A tempogram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/pianist_tempogram.png) |
| :-: |
| *A tempogram* |

Estimating musical tempo meaningfully is a tricky thing, as it is often a function of not just onsets (beats), but the underlying harmonic structure as well. `tempogram` only relies on onsets to make its estimation, which can in some cases identify the most common beat frequency as the "tempo" (rather than the _actual_ musical tempo).

Here is how you can use the `audio.tempogram` *method* of `MgVideo`:

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi') # load video in MgVideo
tempogram = source_video.audio.tempogram() # returns an MgFigure
```

There is also the possibility to use the `tempogram` method directly with the `MgAudio` class. Since it does not require an `MgVideo` (which in turn requires video files), you can use this to work with audio files as well.

```python
source_audio = musicalgestures.MgAudio('/path/to/source/audio.mp3') # load audio in MgAudio
tempogram = source_audio.tempogram() # returns an MgFigure
```

For more information about `tempogram` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_audio.md#mgaudiotempogram).

## <a name="hpss"></a>Harmonic Percussive Source Separation (HPSS)
It is possible to separate the harmonic and percussive components of an audio file by computing median-filtering harmonic percussive source separation (HPSS). This allows to to generate masks which are then applied to the original spectrogram to separate the harmonic and percussive parts of the signal. Moreover, it is also possible to add a third residual component in order to capture the sounds that lie in between the clearly harmonic and percussive sounds of the audio signal.  

| ![Harmonic Percussive Source Separation of a spectrogram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/hpss.png) |
| :-: |
| *Harmonic Percussive Source Separation of a spectrogram* |

To compute harmonic and percussive components use the `audio.hpss` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
hpss = source_video.audio.hpss() # returns an MgImage with the HPSS

# possible to add a residual component
residual = source_video.hpss(residual=True)
```

There is also the possibility to use the `hpss` method directly with the `MgAudio` class. Since it does not require an `MgVideo` (which in turn requires video files), you can use this to work with audio files as well.

```python
source_audio = musicalgestures.MgAudio('/path/to/source/audio.mp3') # load audio in MgAudio
hpss = source_audio.hpss() # returns an MgFigure

# possible to add a residual component
residual = source_audio.hpss(residual=True)
```

For more information about `hpss` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_audio.md#mgaudiohpss).

## <a name="ssm"></a>Self-Similarity Matrix (SSM)

In order to look for audio periodicities, it is possible to compute [Self-Similarity Matrices](https://en.wikipedia.org/wiki/Self-similarity_matrix) (SSMs) of `spectrogram`, `chromagram` or `tempogram` by converting the input signal into a suitable feature sequence and comparing each element of the feature sequence with all other elements of the sequence. 

SSMs can also be computed on `motiongrams` or `videograms` input features. More information [here](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#ssm).

| ![Self-Similarity Matrix of a chromgram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/chroma_ssm.png) |
| :-: |
| *Self-Similarity Matrix of a chromagram* |

To create them use the `ssm` method:
```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
chromassm = source_video.ssm(features='chromagram', cmap='magma', norm=2) # returns an MgImage with the chromagram SSM
# view results
chromassm.show() # view chromagram SSM
# or get it from the source MgVideo
source_video.show(key='ssm') 

# possible to change audio descriptors features
spectrossm = source_video.ssm(features='spectrogram')
```

There is also the possibility to use the `ssm` method directly with the `MgAudio` class. Since it does not require an `MgVideo` (which in turn requires video files), you can use this to work with audio files as well.

```python
source_audio = musicalgestures.MgAudio('/path/to/source/audio.mp3') # load audio in MgAudio
spectrossm = source_audio.ssm(features='spectrogram') # returns an MgFigure
```

For more information about `ssm` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_ssm.md#mg_ssm).

## <a name="descriptors"></a>Descriptors

Additionally, you can also get a collection of audio descriptors via `descriptors`. This collection includes:
- RMS energy,
- spectral flatness, 
- spectral centroid, 
- spectral bandwidth, 
- and spectral rolloff.

RMS energy is often used to get a perceived loudness of the audio signal. Spectral flatness indicates how _flat_ the graph of the spectrum is at a given point in time. Noisier signals are more flat than harmonic ones. The spectral centroid shows the centroid of the spectrum, spectral bandwidth marks the the frequency range where power drops by less than half (at most −3 dB). Spectral rolloff is the frequency below which a specified percentage of the total spectral energy, e.g. 85%, lies. `descriptors` draws two rolloff lines: one at 99% of the energy, and another at 1%.

| ![Spectral descriptors](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/pianist_descriptors.png) |
| :-: |
| *Spectral descriptors* |

Here is how you can use the `audio.descriptors` *method* of `MgVideo`:

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi') # load video in MgVideo
descriptors = source_video.audio.descriptors() # returns and MgFigure
```
There is also the possibility to use the `descriptors` method directly with the `MgAudio` class. Since it does not require an `MgVideo` (which in turn requires video files), you can use this to work with audio files as well.

```python
source_audio = musicalgestures.MgAudio('/path/to/source/audio.mp3') # load audio in MgAudio
descriptors = source_audio.descriptors() # returns an MgFigure
```

For more information about `descriptors` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_audio.md#mgaudiodescriptors).The Musical Gestures Toolbox includes several tools to extract data from audio-visual content, and many of these tools output figures (or images) to visualize this time-varying data. In this chapter we take a closer look on how we can customize and combine figures and images from the toolbox.

## Titles

By default the figures rendered by the toolbox automatically get the title of the source file we analyzed. We can also change this by providing a title as an argument to the function or method we are using. Here are some examples:

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi') # source video as an MgVideo
motionplots = source_video.motionplots(title='My Video - Motion Plots') # motion plots
spectrogram = source_video.audio.spectrogram(title='My Video - Spectrogram') # spectrogram
tempogram = source_video.audio.tempogram(title='My Video - Tempogram') # tempogram
descriptors = source_video.audio.descriptors(title='My Video - Spectral Descriptors') # descriptors
```

## Helper classes: MgFigure, MgImage, and MgList

When we work with video files in `musicalgestures` we almost always use `MgVideo`, [preprocess](https://github.com/fourMs/MGT-python/wiki/3-%E2%80%90-Preprocessing) the videos via the objects' arguments and apply further [processes](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes) via class methods.
We use similar helper classes for working with [Matplotlib](https://matplotlib.org/) figures, and image files. [MgFigure](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_utils.md#mgfigure) is our way to make matplotlib figures reusable and modular, and [MgImage](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_utils.md#mgimage) serves a similar purpose when it comes to images. Additionally, we also have our extended `list` implementation with [MgList](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_mglist.md#mglist) that replicates more-or-less the same functionality as normal Python lists, but with some methods that make it easy to [stack MgFigures, MgImages, or MgLists of these](https://github.com/fourMs/MGT-python/wiki/6-%E2%80%90-Figures,-Images,-Lists#combining-figures-and-images).

### MgFigure

[MgFigure](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_utils.md#mgfigure) offers an organized, comfortable way to represent the type of the figure and its data, so that we can reuse it in other figures. It implements the `show` method which is used across the `musicalgestures` package to show the content of an object. In the case of `MgFigure` this will show the internal `matplotlib.pyplot.figure` object.

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi') # source video as an MgVideo
spectrogram = source_video.audio.spectrogram() # spectrogram
spectrogram.show() # show internal figure
spectrogram.figure # this also works
```

What is more important is that each `MgFigure` has a `figure_type` attribute. This is what you see when you `print` (or in a notebook, evaluate) them:

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
spectrogram = source_video.audio.spectrogram()
print(spectrogram) # MgFigure(figure_type='audio.spectrogram')
```

Each `MgFigure` object has a `data` attribute, where we store all the related data to be able to recreate the figure elsewhere. You never really have to interact with this attribute directly, unless you want to look under the hood:

```python
# see what kind of entries we have in our spectrogram figure
print(spectrogram.data.keys())  # dict_keys(['hop_size', 'sr', 'of', 'S', 'length'])
# see the length (in seconds) of the source file
print(spectrogram.data['length']) # 97.62
```

You can also get the rendered image file corresponding to the `MgFigure` object.

```python
print(spectrogram.image) # MgImage('path/to/the/image.png')
```

Another attribute of `MgFigure` is called `layers`. We will get back to this [in a bit](https://github.com/fourMs/MGT-python/wiki/6-%E2%80%90-Figures,-Images,-Lists#combining-figures-and-images), for now let's just say that when an `MgFigure` object is in fact a composition of other `MgFigure`, `MgImage` or `MgList` objects, we have access to all those in the `layers` of the "top-level" `MgFigure`.

### MgImage

[MgImage](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_utils.md#mgimage) is a simple class that takes a `filename` (path) on initialization, and implements the `show` method that is used across `musicalgestures`.

```python
img = musicalgestures.MgImage('path/to/the/image.png') # create an MgImage object
img.show() # shows the image in a separate window
img.show(mode="notebook") # embeds the image in a jupyter notebook
print(img) # MgImage('path/to/the/image.png')
print(img.filename) # path/to/the/image.png
print(img.of) # path/to/the/image
print(img.fex) # .png
```

### MgList

Another versatile tool in our hands is [MgList](https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_mglist.md#mglist). It works more-or-less as an ordinary list, and it is specifically designed for working with objects of the `musicalgestures` package. Here is an example how to use it:

```python
source_video = musicalgestures.MgVideo('/path/to/source/video.avi')
spectrogram = source_video.audio.spectrogram() # create a spectrogram (returns an MgFigure)
tempogram = source_video.audio.tempogram() # create a tempogram (returns an MgFigure)
my_list = musicalgestures.MgList(spectrogram, tempogram) # create an MgList of the two MgFigures
print(my_list) # MgList('[MgFigure(figure_type='audio.spectrogram'), MgFigure(figure_type='audio.tempogram')]')
```

`MgList` also implements many of the `list` feaures you already know:

```python
# how many objects are there?
print(f'There are {len(my_list)} objects in this MgList!') # There are 2 objects in this MgList!

# which one is the 2nd?
print(f'The second object is a(n) {my_list[1]}.') # The second object is a(n) MgFigure(figure_type='audio.tempogram').

# change the 2nd element to a descriptors figure instead:
descriptors = source_video.audio.descriptors() # create an MgFigure with the audio descriptors
my_list[1] = descriptors
print(f'The second object is now {my_list[1]}.') # The second object is now MgFigure(figure_type='audio.descriptors').

# add the tempogram figure to the list:
my_list += tempogram
print(f'Now there are {len(liszt_list)} objects in this MgList. These are:')
for element in my_list:
    print(element)
# Now there are 3 objects in this MgList. These are:
# MgFigure(figure_type='audio.spectrogram')
# MgFigure(figure_type='audio.descriptors')
# MgFigure(figure_type='audio.tempogram')

# fun fact: videograms() returns an MgList with the horizontal and vertical videograms (as MgImages)
videograms = source_video.videograms()
print(videograms) # MgList('[MgImage('path/to/horizontal/videogram.png'), MgImage('path/to/vertical/videogram.png')]')

# MgList.show() will call show() on all its objects in a succession
videograms.show() # will show both videograms

# add two MgLists
everything = videograms + my_list
print('everything:', everything) # everything: MgList('[MgImage('path/to/horizontal/videogram.png'), MgImage('path/to/vertical/videogram.png'), MgFigure(figure_type='audio.spectrogram'), MgFigure(figure_type='audio.descriptors'), MgFigure(figure_type='audio.tempogram')]')
```

## Combining figures and images

One of the most useful methods of `MgList` is `as_figure`. It allows you to conveniently compose a stack of plots, time-aligned, and with a vertical order you specify.

The workflow:
1. Create the MgFigures and MgImages (or MgLists of these) you want to stack together,
2. Collect all of them into an MgList,
3. Call `as_figure`. The first element in the Mglist will correspond to the top figure in the stack, and the last element to the bottom figure.

Here is an example (following the code above):

```python
fig_everything = everything.as_figure(title='Liszt - Mephisto Waltz No. 1')
```

| ![A time-aligned figure-stack](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/pianist_stacked_figures.png) |
| :-: |
| *A time-aligned figure-stack* |
When working with the `motion` method, there is an option to [filter](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/documentation/_filter.md#filter_frame) the video frames _after_ calculating the [absolute difference](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes#motion-video) between subsequent frames.

The [threshold filter](https://en.wikipedia.org/wiki/Thresholding_(image_processing)) basically "removes" pixels (ie. turns them to black) if their luminosity is under a defined threshold. In our implementation the `thresh` parameter works in a normalized space: 0 to 1 for 0% and 100% respectively, where 100% means white.

Finding the right `thresh`old value is crucial for accurate motion extraction. Let's see a few examples.

## Example 1 | `thresh=0`

Here is an example of extracting the motion without any threshold. This will result in a result in which much of the background noise will be visible, including traces of keyframes if the video file has been compressed.

```python
source = musicalgestures.MgVideo('/path/to/source/video.avi', starttime=5, endtime=10, skip=0, contrast=100, brightness=20)
motiongrams = source.motiongrams(thresh=0.0)
```

|![Vertical motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/filtering_nofilter_mgx.png)|
|:-:|
|![Horizontal motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/filtering_nofilter_mgy.png)|
|*Vertical (upper) and horizontal (lower) motiongrams, no threshold filter*|

## Example 2 | `thresh=0.02`

Adding just a little bit of thresholding (0.02 here) will drastically improve the final result.

|![Vertical motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/filtering_filter02_mgx.png)|
|:-:|
|![Horizontal motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/filtering_filter02_mgy.png)|
|*Vertical (upper) and horizontal (lower) motiongrams, 2% threshold filter*|

## Example 3 | `thresh=0.1`

The standard threshold value (0.1) generally works well for many types of videos.

|![Vertical motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/filtering_filter10_mgx.png)|
|:-:|
|![Horizontal motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/filtering_filter10_mgy.png)|
|*Vertical (upper) and horizontal (lower) motiongrams, 10% threshold filter*|

## Example 4 | `thresh=0.5`

A more extreme value (for example 0.5) will remove quite a lot of the content, but may be useful in some cases with very noisy videos.


|![Vertical motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/filtering_filter50_mgx.png)|
|:-:|
|![Horizontal motiongram](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/filtering_filter50_mgy.png)|
|*Vertical (upper) and horizontal (lower) motiongrams, 50% threshold filter*|

As the above examples have shown, choosing the thresholding value is important for the final output result. While it often works to use the default value (0.1), you may improve the result by testing different thresholds.A simple workflow for using the Musical Gestures Toolbox can be the following:
- 1. Creating an MgVideo which loads a video file and optionally applies some preprocessing to it.
- 2. Calling a process on the MgVideo.
- 3. Viewing the result.

Something like this:

```python
source = musicalgestures.MgVideo('/path/to/source/video.avi', starttime=5, endtime=15, skip=3) # load video, apply preprocessing
source.motion() # call a process on it
source.show(key='motion') # view the result
```

This is convenient if you want to apply several different processes on the same input video.

```python
source = musicalgestures.MgVideo('/path/to/source/video.avi', starttime=5, endtime=15, skip=3) # load and preprocess video
source.motion() # render a motion video from the source video
source.history() # render a history video from the source video
source.average() # render an average image from the source video
```

## Simple chaining

The Musical Gestures Toolbox also offers an alternative workflow in case you want to apply a process on the result of a previous process. Although `show()` is not really a process (ie. it does not yield a file as a result) it can provide a good example of the use of chaining:

```python
# this...
source.motion().show()

# ...is the equivalent of this!
source.motion()
source.show(key='motion')
```

It also works with images:

```python
source.average().show()
```

## One-liners

But chaining can go further than this. How about reading (and preprocessing) a video, rendering its motion video, the motion history and the average of the motion history, with showing the *_motion_history_average.png* at the end - all as a one-liner?!

```python
musicalgestures.MgVideo('/path/to/source/video.avi', skip=4, crop='auto').motion().history().average().show()

# equivalent without chaining
source = musicalgestures.MgVideo('/path/to/source/video.avi', skip=4, crop='auto')
motionvideo = source.motion()
motionhistory = motionvideo.history()
motionhistory.average()
motionhistory.show(key='average')
```

## Examples

```python
# rendering and viewing the motion video 
musicalgestures.MgVideo('/path/to/source/video.avi', skip=4).motion().show()

# rendering the motion video, the motion history video, and viewing the latter
musicalgestures.MgVideo('/path/to/source/video.avi', skip=3).motion().history(normalize=True).show()

# rendering the motion video, the motion average image, and viewing the latter
musicalgestures.MgVideo('/path/to/source/video.avi', skip=15).motion().average().show()
```
While working with the Musical Gestures Toolbox, you probably end up generating a lot of videos and images, while tweaking the tools to your needs. For this it is handy to know how the toolbox handles file names. There are basically two parameters to keep in mind: `target_name` and `overwrite`.

## `target_name`

`target_name` is what the name of the output file should be. In all cases there are simple default values that will append some suffix to the source file name. Let's say you use `average` on *dance.avi* then by default (with `target_name=None`) the output file will be *dance_average.png* put into the same folder as *dance.avi*.

If you need a more specific output file name, or perhaps you need to put the results in a different location, you can specify a `target_name`. In this case the target name should be a path. Relative and absolute file names both work, but keep in mind that they are independent from your source file location. (So relative paths are *still* relative to the current working directory of your interpreter as normally.)

## `overwrite`

Additionally to defining a target output file name and location, you can also decide if subsequent runs of the same process should keep or overwrite earlier results. `overwrite` is a boolean parameter, and if it is `False` (which is the default setting) then whatever is the `target_name` it will be silently incremented if there is already a file in the destination folder having the same name. 

For example: you run `history` on *dance.avi* for the first time and you get *dance_history.avi*. Now you go back to your code, and change the `history_length` to 20 (instead of the default 10) frames, to get a longer video delay. If you now run the code again with `overwrite=False` you will get *dance_history_0.avi* as a result, even though the `target_name` was "dance_history.avi". With the increment "_0" at the end of the file name we avoided to overwrite *dance_history.avi* that was already there from the previous run. If we would run the code again, it would produce *dance_history_1.avi*, then *dance_history_2.avi*, and so on.

This can be really useful to track your progress and to save several version of the same process with ease. However, if you don't need all the previous result, you can just turn this feature off by specifying `overwrite=True`.A project from the [fourMs Lab](http://fourms.uio.no/), RITMO Centre for Interdisciplinary Studies in Rhythm, Time and Motion, Department of Musicology, University of Oslo.<img align=right src="https://github.com/fourMs/MGT-python/assets/114316/596fa40b-6814-4fe4-adda-74af6283f28f">

The [Musical Gestures Toolbox for Python](https://github.com/fourMs/MGT-python) is a collection of high-level modules targeted at researchers working with video recordings. It includes visualization techniques such as motion videos, motion history images, and motiongrams; techniques that, in different ways, allow for looking at video recordings from different temporal and spatial perspectives. It also includes basic computer vision analysis, such as extracting the quantity and centroid of motion, and using such features in analysis.

The toolbox was initially developed to analyze music-related body motion (of musicians, dancers, and perceivers) but is equally helpful for other disciplines working with video recordings of humans, such as linguistics, pedagogy, psychology, and medicine.

## Comprehensive Examples & Documentation

We've recently added a complete set of modern examples and enhanced documentation:

### Ready-to-Run Examples
- **[Advanced Video Processing](https://github.com/fourMs/MGT-python/blob/master/examples/advanced_video_processing.py)** - Complete motion analysis workflow with custom preprocessing
- **[Audio Analysis](https://github.com/fourMs/MGT-python/blob/master/examples/audio_analysis_example.py)** - Waveforms, spectrograms, and audio features
- **[Batch Processing](https://github.com/fourMs/MGT-python/blob/master/examples/batch_processing_example.py)** - Process multiple videos efficiently
- **[Pose Estimation](https://github.com/fourMs/MGT-python/blob/master/examples/pose_estimation_example.py)** - Human pose tracking and analysis

### Enhanced Documentation
- [Complete Documentation Site](https://mgt-python.readthedocs.io/)
- [Examples Overview](https://github.com/fourMs/MGT-python/blob/master/examples/README.md)
- [Quick Start Tutorial](https://github.com/fourMs/MGT-python/blob/master/docs/quickstart.md)

## Functionality

The Musical Gestures Toolbox contains functions to analyze and visualize video, audio, and motion capture data. There are three categories of functions:

- Preprocessing (trimming, cropping, color adjustments, etc.)
- Visualization (video playback, image display, plotting)
- Processing (videograms, average images, motion images, etc.)

### Getting Started Options

1. **For Quick Start**: Check out our [new examples](https://github.com/fourMs/MGT-python/tree/master/examples/) - modern Python scripts you can run immediately
2. **For Learning**: Use the [traditional Jupyter Notebook](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb) or run it [in Colab](https://colab.research.google.com/github/fourMs/MGT-python/blob/master/musicalgestures/MusicalGesturesToolbox.ipynb)
3. **For Reference**: Browse the detailed function documentation in this wiki

## Wiki Navigation

This wiki provides detailed documentation for individual MGT functions:

- **[Installation](0-‐-Installation)** - Setup instructions for all platforms
- **[Video Basics](1-‐-Video-Basics)** - Understanding video processing concepts
- **[Loading Videos](2-‐-Loading-and-showing-videos)** - How to load and display videos
- **[Preprocessing](3-‐-Preprocessing)** - Video preprocessing techniques
- **[Video Analysis](4-‐-Video‐based-Processes)** - Motion analysis and visualization
- **[Audio Analysis](5-‐-Audio‐based-Processes)** - Audio processing functions
- **[Output Management](6-‐-Figures,-Images,-Lists)** - Working with results
- **[Filtering Effects](7-‐-The-Effects-of-Filtering)** - Understanding filter parameters
- **[Function Chaining](8-‐-Chaining)** - Combining multiple operations
- **[File Naming](9-‐-Output-File-Names)** - Output file conventions

## Backend

The speed and efficiency of the MGT are made possible by the excellent [FFmpeg](https://ffmpeg.org/) project. Many of the toolbox functions are Python wrappers/bindings on FFmpeg commands called in a subprocess.

## Problems

Please help improve the toolbox by adding bugs and feature requests in the [issues](https://github.com/fourMs/MGT-python/issues) section.
