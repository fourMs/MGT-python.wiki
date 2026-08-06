For complete documentation see [Loading & Showing](https://fourms.github.io/MGT-python/user-guide/loading/) on the docs site.

---

To work with video files in `musicalgestures`, use the `MgVideo` class. All the more advanced processing functions are methods of `MgVideo`.

## Loading

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.mp4')
```

## Showing

```python
mv.show()                   # opens in a separate window (FFplay)
mv.show(mode='notebook')    # embeds inline in a Jupyter notebook
```

Use the `key` parameter to display a computed result. Each key points at the latest rendering of that result:

```python
mv.motionvideo()
mv.show(key='motion')           # shows the motion video

mv.motionvideo(threshold=0.15)
mv.show(key='motion')           # shows the latest rendering
```

## Info

```python
mv.info()           # all metadata
mv.info('video')    # video stream only
mv.info('audio')    # audio stream only
mv.info('frame')    # I/P/B frame type distribution plot
```
