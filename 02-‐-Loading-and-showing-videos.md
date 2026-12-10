Working with a recording starts by opening it once and then asking it questions. In
the toolbox, the opened recording is an `MgVideo` object. It is made from a file, and
every analysis afterwards is a method on it, much as a document is opened once and then
searched, scrolled and printed from the same window.

Prerequisites: [00 Installation](00-‐-Installation) and [01 Video Basics](01-‐-Video-Basics).

## Loading

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.mp4')
```

`MgVideo` accepts most common video formats, including MP4, AVI, MOV and MKV. The constructor also takes preprocessing arguments—trimming, cropping, rotation and more—which are the topic of the next chapter, [Preprocessing](03-‐-Preprocessing).

## Showing

```python
mv.show()                   # opens in a separate window (FFplay)
mv.show(mode='notebook')    # embeds inline in a Jupyter notebook
```

In notebook mode, `show()` converts the video to MP4 automatically if the format is not browser-compatible. In notebook environments such as Jupyter and Colab, notebook mode is always used regardless of the `mode` argument.

### Showing results by key

After running a process on a video, the result is attached to the source `MgVideo`. The `key` parameter on `show()` displays a previously computed result without keeping a reference to the return value. Each key points at the latest rendering of that result:

```python
mv.motionvideo()
mv.flow.dense()

mv.show(key='motion')       # shows the motion video
mv.show(key='dense')        # shows the dense optical flow video

mv.motionvideo(threshold=0.15)
mv.show(key='motion')       # shows the newly rendered motion video
```

![Dense optical flow of dancer.avi, as mv.show(key='dense') plays it: hue gives the direction of motion and brightness its speed](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/flow_dense.gif)

The results themselves (motion video, motiongram, videogram, optical flow) are made by the methods of [04 Video-based Processes](04-‐-Video‐based-Processes), and the terms are defined on [Concepts](https://fourms.github.io/MGT-python/concepts/#terms). Common keys include `'motion'`, `'history'`, `'ssm'`, `'plot'`, `'sparse'`, `'dense'` and `'pose'`. The orientation keys name the direction time runs in the picture: `'horizontal'` shows the y-motiongram (or the videogram drawn the same way), and `'vertical'` the x-motiongram; [Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names) on the documentation site compares the two. The full key table is on the [reference page](https://fourms.github.io/MGT-python/user-guide/loading/).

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

![Size of each frame in a compressed video, by frame type (I, P and B), as info('frame') draws it](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/ipb.png)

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

![A frame of dancer.avi and of pianist.avi, each with the frame size, frame count, frame rate and duration that the properties report](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_loading_info.png)

*The two example videos with the values `mv.width`, `mv.height`, `mv.length`, `mv.fps` and `mv.duration` return for them.*

`mv.length` is the frame count, not the duration in seconds. The summary's `duration` field is derived from `mv.length`. For time, read `mv.duration`.

When an analysis asks for a frame rate, pass `mv.fps`, not a number typed into the script. [Video Basics](01-‐-Video-Basics) shows why a typed rate is dangerous. Which functions take a rate, and how to check a file's declared rate against its own contents, is set out under [the frame rate](https://fourms.github.io/MGT-python/user-guide/loading/#the-frame-rate-and-what-it-costs-to-be-wrong-about-it) on the docs site.

## Reference

- [Loading and Showing](https://fourms.github.io/MGT-python/user-guide/loading/) on the documentation site: the reference for this chapter
