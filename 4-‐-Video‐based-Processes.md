In this chapter you can find all the tools in the MusicalGestures Toolbox to analyze and visualize motion data in your videos. These include:
- `motion()`: The most frequently used function, generates a *_motion* video, horizontal and vertical motiongrams, and plots about the centroid and quantity of motion found in the video.
- `motionvideo()`: A fast shortcut to only render the *_motion* video.
- `motiongrams()`: A fast shortcut to `motion()` that only outputs the motiongrams.
- `motiondata()`: A shortcut to only output the motion data as a csv file.
- `videograms()`: Outputs the videograms.
- `history()`: Renders a *_history* video by layering the last n frames on the current frame for each frame in the video.
- `average()`: Renders an *_average* image of all frames in the video.
- `flow.sparse()`: Renders a *_sparse* optical flow video.
- `flow.dense()`: Renders a *_dense* optical flow video.
- `pose()`: Renders a *_pose* human pose estimation video, and optionally outputs the pose data as a csv file.

## The workflow: Classes, methods, results
The above mentioned tools are in fact all class methods of the `MgObject` class. The usual workflow with MGT is to
1. Load a video into an `MgObject` (and optionally applying some preprocessing)
2. Apply an analysis/visualization process on the video by called some method on the `MgObject` (as in `my_mg_object.some_process()`)
3. Use the results of the process (view the rendered video or image, plot the analysis, reuse result in another process)

## Motion analysis

By calling the `motion()` method, we will generate a number of files from the input video, in the same location as the source file.

These include:
- *<input_filename>_motion.avi*: The motion video that is used as the source for the rest of the analysis.
- *<input_filename>_mgx.png*: A horizontal motiongram.
- *<input_filename>_mgy.png*: A vertical motiongram.
- *<input_filename>_motion_com_qom.png*: An image file with plots of centroid and quantity of motion
- *<input_filename>_motion_csv*: A text file containing time, quantity of motion, and centroid for each frame in the video

### Motion Video

The video output of `motion` is meant to separate the movement from a static background. It is based on a widespread video analysis technique called "frame difference". Here we create a motion image by calculating the absolute pixel difference between subsequent frames in the video file:

![A *motion image* is created by subtracting subsequent frames in a video file (Frame(2) - Frame(1)).](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/motion-image_640.jpg)

*frame(motion) = | frame(t<sub>1</sub>) - frame(t<sub>0</sub>) |*

The result is an image where only the pixels that have changed between the frames are displayed. This can be interesting in itself, but motion images are also the starting point for many other video visualization and analysis techniques.

A motion video is a series of motion images, showing only the motion happening between the two last frames in the original video file.

To render a motion video using `musicalgestures` consider the following:
```python
source_video = musicalgestures.MgObject('/path/to/source/video.avi') # load the video
motion_video = source_video.motion() # process the video
motion_video.show() # view the result
source_video.show(key='motion') # another way to view the result, since the rendered motion video is now also referenced at the source `MgObject`
```

By default the `motion` method also generates horizontal and vertical motiongrams, a motion plot, and a text file with the analyzed motion data. If you want to skip everything else and *just* want the video you can use the `motionvideo` shortcut:
```python
source_video = musicalgestures.MgObject('/path/to/source/video.avi')
motion_video = source_video.motionvideo() # only renders the video (faster!)
```
Note that `motionvideo` is considerably faster than `motion`. This is because we don't need to analyze the motion in the frames, so we can use [and FFmpeg-based function](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/documentation/_utils.md#motionvideo_ffmpeg) as a backend to quickly render the motion video. In `motion` we need to iterate through the video frames in Python (using the OpenCV backend) to analyze them, which is considerably slower.

### Motiongrams

While a motion history image may reveal information about a motion sequence's spatial aspects over a fairly short period of time, it is possible to use a motiongram to display longer sequences. This display is created by plotting the normalized mean values of the rows of a series of motion images. The motiongram makes it possible to see both the location and quantity of motion of a video sequence over time and is thus an efficient way of visualizing longer motion sequences.

![Sketch of the calculation of a motiongram.](https://github.com/fourMs/MGT-python/blob/master/wiki_pics/motiongram_640.jpg)

A motiongram is only a reduced display of a series of motion images, with no analysis being done. It might help to think of the motiongram as a display of a collapsed series of pictures, or “stripes,” where each “stripe” summarizes a whole motion image's content.

Dependent on the video file's frame rate, motiongrams can be created from recordings as short as a few seconds to several hours. Short recordings can follow detailed parts of a body, particularly if there are relevant colors in the image. In contrast, motiongrams of longer recordings will mainly reveal larger sections of motion. Motiongrams work well together with audio spectrograms and other types of temporal displays such as graphs of motion or sound features.

By default the `motion` method also generates both horizontal and vertical motiongrams.

```python
source_video = musicalgestures.MgObject('/path/to/source/video.avi')
source_video.motion() # this renders the motiongrams as well
source_video.show(key='mgx') # show horizontal motiongram
source_video.show(key='mgy') # show vertical motiongram
```

There is also a shortcut to *only* render the motiongrams.
```python
source_video = musicalgestures.MgObject('/path/to/source/video.avi')
motiongrams = source_video.motiongrams() # this renders only the motiongrams
motiongrams.show() # show both motiongrams
```