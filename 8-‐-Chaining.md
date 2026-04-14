A simple workflow for using the Musical Gestures Toolbox can be the following:

## Canonical Reference (Docs)

For canonical examples and API behavior, use:

- https://github.com/fourMs/MGT-python/blob/master/docs/quickstart.md
- https://github.com/fourMs/MGT-python/blob/master/docs/examples.md
- https://github.com/fourMs/MGT-python/blob/master/docs/user-guide/core-classes.md

This wiki page focuses on chaining patterns and one-liner workflows.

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
