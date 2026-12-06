Analyses often come in sequences: trim the video, extract the motion, draw the
motiongram. Every analysis method returns its result object (`MgVideo`, `MgImage`, or
`MgFigure`), so a sequence can be written as one line, with each call feeding the next:

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi', skip=4, crop='auto')

mv.motion().show()
mv.motionvideo().history().show()
mv.motionvideo().blend(component_mode='average').show()

mg.MgVideo('/path/to/video.avi', skip=4, crop='auto').motion().history().average().show()
```

The basic non-chained workflow is equivalent and sometimes clearer:

```python
mv = mg.MgVideo('/path/to/video.avi', starttime=5, endtime=15, skip=3)
mv.motion()
mv.history()
mv.show(key='motion')
mv.show(key='history')
```

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes) and [06 Figures, Images, Lists](06-‐-Figures,-Images,-Lists).

## Reference

- [Working with Results](https://fourms.github.io/MGT-python/user-guide/results/#method-chaining) on the documentation site
