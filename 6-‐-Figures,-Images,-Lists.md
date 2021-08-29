The Musical Gestures Toolbox includes several tools to extract data from audio-visual content, and many of these tools output figures (or images) to visualize this time-varying data. In this chapter we take a closer look on how we can customize and combine figures and images from the toolbox.

## Titles

By default the figures rendered by the toolbox automatically get the title of the source file we analyzed. We can also change this by providing a title as an argument to the function or method we are using. Here are some examples:

```python
source_video = musicalgestures.MgObject('/path/to/source/video.avi') # source video as an MgObject
motionplots = source_video.motionplots(title='My Video - Motion Plots') # motion plots
spectrogram = source_video.audio.spectrogram(title='My Video - Spectrogram') # spectrogram
tempogram = source_video.audio.tempogram(title='My Video - Tempogram') # tempogram
descriptors = source_video.audio.descriptors(title='My Video - Spectral Descriptors') # descriptors
```

## Helper classes: MgFigure, MgImage, and MgList

When we work with video files in `musicalgestures` we almost always use `MgObject`s, [preprocess](https://github.com/fourMs/MGT-python/wiki/3-%E2%80%90-Preprocessing) the videos via the objects' arguments and apply further [processes](https://github.com/fourMs/MGT-python/wiki/4-%E2%80%90-Video%E2%80%90based-Processes) via class methods.
We use similar helper classes for working with [Matplotlib](https://matplotlib.org/) figures, and image files. [MgFigure](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/documentation/_utils.md#mgfigure) is our way to make matplotlib figures reusable and modular, and [MgImage](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/documentation/_utils.md#mgimage) serves a similar purpose when it comes to images. Additionally, we also have our extended `list` implementation with [MgList](https://github.com/fourMs/MGT-python/blob/master/musicalgestures/documentation/_mglist.md#mglist) that replicates more-or-less the same functionality as normal Python lists, but with some methods that make it easy to stack MgFigures, MgImages, or MgLists of these.

### MgFigure

As we have `MgObject` for videos and `MgImage` for images, we also use a dedicated data structure for `matplotlib` figures: the `MgFigure`. Normally, you don't need a custom data-structure to just deal with a figure, but `MgFigure` offers an organized, comfortable way to represent the type of the figure and its data, so that we can reuse it in other figures. First of all, it implements the `show()` method which is used across the `musicalgestures` package to show the content of an object. In the case of `MgFigure` this will show the internal `matplotlib.pyplot.figure` object:

### MgImage

### MgList

## Combining figures and images

In this section we take a look at how we can compose time-aligned figures easily within the Musical Gestures Toolbox.