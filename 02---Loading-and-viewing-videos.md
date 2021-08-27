## MgObject

To work with video files in `musicalgestures` we use the `MgObject` class. It is responsible for pointing to the file location, performing all preprocessing steps, or keeping tabs on alternate versions of the same file (like .avi and .mp4). All the more advanced processing functions are methods of the `MgObject`. For more detailed information visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/documentation/MODULES.md). Below we show how you can get started.

### Loading a video

To load a video to an `MgObject` all you need to do is to pass the path to the video to the object:
```python
mg = musicalgestures.MgObject('/path/to/source/video.mp4') # mg is now an MgObject pointing to the video file at /path/to/source/video.mp4
```

### Viewing a video

You can watch your video with calling the `show` method on an `MgObject`. There are two modes to choose from. The default `'windowed'` mode will open a video player as a separate window. In `'notebook'` mode the video is embedded into the notebook. Since only mp4, webm and ogg file formats are compatible with browsers, `show` will automatically convert your video to mp4 if necessary. If you use the `musicalgestures` package in Colab, note that `show` will use notebook-mode in any case.

```python
mg = musicalgestures.MgObject('/path/to/source/video.mp4')
mg.show() # by default mode='windowed', so the video will show up in another window (using FFplay)
mg.show(mode='notebook') # if you are working in a Jupyter notebook, you can view the video embedded in it as well
```

#### Referencing results by keys

The `show` method also has an optional `key` parameter. This can be a useful way to reference the result of a process called earlier on a source video (perhaps in a code segment that is not exposed to us). Using `key` also makes sure that we show the latest (most "up-to-date") result. Consider the following example:
```python
source_video = musicalgestures.MgObject('/path/to/source/video.mp4')
source_video.motionvideo()
source_video.flow.dense()
source_video.show(key='motion') # shows the motion video
source_video.show(key='dense') # shows the dense optical flow video
source_video.motionvideo(thresh=0.15) # here we render a new motion video with a higher threshold filter
source_video.show(key='motion') # shows the _new_ motion video
```

For more information about `show` visit the [documentation](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/documentation/_show.md#show).