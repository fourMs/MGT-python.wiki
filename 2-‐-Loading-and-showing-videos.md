To work with video files in `musicalgestures`, we use the `MgVideo` class. It is responsible for pointing to the file location, performing all preprocessing steps, or keeping tabs on alternate versions of the same file (like .avi and .mp4). All the more advanced processing functions are methods of the `MgVideo`. For more detailed information, visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/docs/MODULES.md). 

## Canonical Reference (Docs)

For up-to-date method signatures and options, use:

- https://github.com/fourMs/MGT-python/blob/master/docs/user-guide/core-classes.md
- https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_video.md
- https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_show.md
- https://github.com/fourMs/MGT-python/blob/master/docs/musicalgestures/_info.md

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
source_video.motionvideo(threshold=0.15) # here we render a new motion video with a higher threshold filter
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
```