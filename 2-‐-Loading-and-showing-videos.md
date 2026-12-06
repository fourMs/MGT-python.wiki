Working with a recording starts by opening it once and then asking it questions. In
this toolbox the opened recording is an `MgVideo` object: you make it from a file, and
every analysis afterwards is a method on it, the way you would open a document once and
then search, scroll and print from the same window.

To work with video files in `musicalgestures`, use the `MgVideo` class. All the more advanced processing functions are methods of `MgVideo`.

## Loading

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.mp4')
```

`MgVideo` accepts most common video formats, including MP4, AVI, MOV and MKV. The constructor also takes preprocessing arguments—trimming, cropping, rotation and more—which are the subject of the next chapter, [Preprocessing](3-‐-Preprocessing).

## Showing

```python
mv.show()                   # opens in a separate window (FFplay)
mv.show(mode='notebook')    # embeds inline in a Jupyter notebook
```

In notebook mode, `show()` converts the video to MP4 automatically if the format is not browser-compatible. In notebook environments such as Jupyter and Colab, notebook mode is always used regardless of the `mode` argument.

### Showing results by key

After running a process on a video, the result is attached to the source `MgVideo`. The `key` parameter on `show()` displays a previously computed result without keeping a reference to the return value, and each key points at the latest rendering of that result:

```python
mv.motionvideo()
mv.flow.dense()

mv.show(key='motion')       # shows the motion video
mv.show(key='dense')        # shows the dense optical flow video

mv.motionvideo(threshold=0.15)
mv.show(key='motion')       # shows the newly rendered motion video
```

Common keys include `'motion'`, `'history'`, `'ssm'`, `'plot'`, `'sparse'`, `'dense'` and `'pose'`. The orientation keys select by direction of motion: `'horizontal'` shows the horizontal-motion motiongram or videogram, and `'vertical'` the vertical one. The full key table is on the [reference page](https://fourms.github.io/MGT-python/user-guide/loading/).

## Getting video metadata

`info()` returns technical metadata about the file:

```python
mv.info()           # all metadata (video + audio + format)
mv.info('video')    # video stream only
mv.info('audio')    # audio stream only
mv.info('format')   # container/format only
```

For a quick human-readable overview, use `info('summary')`. It prints resolution, frame count, fps, colour mode, video codec and profile, colour profile, and audio codec, sample rate and bit rate, and returns the values as a dict:

```python
summary = mv.info('summary')
# File:         video.avi
# Resolution:   1920 × 1080 px
# Frames:       750  @  25 fps
# Color:        color
# Video codec:  h264 (High)
# Audio:        aac (48,000 Hz, 192 kbps)
# File size:    42.3 MB
print(summary['fps'], summary['video_codec'])
```

To inspect the compression frame types in the video:

```python
mv.info('frame')                    # renders a plot of I/P/B frame distribution
mv.info('frame', autoshow=False)    # returns the dataframe without plotting
```

## Key properties

```python
mv.filename     # full file path
mv.width        # frame width in pixels
mv.height       # frame height in pixels
mv.length       # frame count (use mv.n_frames as a clearer alias)
mv.duration     # duration in seconds
mv.fps          # frame rate
mv.color        # True for colour, False for grayscale
```

Note that `mv.length` is the frame count, not the duration in seconds. The summary's `duration` field is derived from `mv.length`, so read `mv.duration` when you need time.

When an analysis asks for a frame rate, hand it `mv.fps` rather than a number typed into the script. Why a typed rate is dangerous is taught in [Video Basics](1-‐-Video-Basics); which functions take a rate, and how to check a file's declared rate against its own contents, is set out under [the frame rate](https://fourms.github.io/MGT-python/user-guide/loading/#the-frame-rate-and-what-it-costs-to-be-wrong-about-it) on the docs site.

The next chapter, [Preprocessing](3-‐-Preprocessing), covers trimming, cropping and the other adjustments you can make before analysis begins.

## Reference

- [Loading and Showing](https://fourms.github.io/MGT-python/user-guide/loading/) on the documentation site: the reference for this chapter
