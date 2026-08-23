For complete documentation see [Working with Results](https://fourms.github.io/MGT-python/user-guide/results/) on the docs site.

---

Analysis methods return one of three result types:

- `MgFigure` — wraps a Matplotlib figure with its raw data (`figure`, `figure_type`, `data`, `image`, `layers`)
- `MgImage` — wraps a saved image file (`filename`, `of`, `fex`)
- `MgList` — ordered collection; supports indexing, `len()`, `show()`, `+=`, `+`, and `as_figure()`

## Results are also kept on the object

A method returns its result and also stores it on the video, under a name that
says what it is: `_video`, `_image`, `_figure` or `_audio`.

```python
mv.motion()
mv.motion_video        # the MgVideo the call produced
mv.motion_plot_image   # and the plot it drew on the way
```

They are declared on the class, so an editor completes them. `show(key=...)`
looks them up, which is why `mv.show(key='plot')` finds a plot only after
`motionplots()` has run. The full table is on the
[Working with Results](https://fourms.github.io/MGT-python/user-guide/results/)
page.

Several attributes were renamed to say what they hold, and the old names keep
working until 2.0: `motiongram_x` and `motiongram_y` are
`motiongram_vertical_image` and `motiongram_horizontal_image` (named for the
picture rather than the axis that was collapsed, which read backwards), the
videograms match, and `motion_plot`, `ssm_fig`, `ssm_combined`, `pose_average`,
`pose_trajectories` and `movement_beat_statistics` all gained the suffix for
their type.

One has no old-name alias, deliberately. `pixelarray()` is the method that
computes the frame average, and its result used to be stored as `pixelarray`
too, which hid the method and made a second call raise `TypeError`. The result
is `frameaverage_image` now and the method keeps its name.

## Collecting and stacking results

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')

spectrogram = mv.audio.spectrogram()
tempogram   = mv.audio.tempogram()
descriptors = mv.audio.descriptors()

my_list = mg.MgList(spectrogram, tempogram, descriptors)
my_list.show()                              # show each item
my_list.as_figure(title='Analysis')         # stacked time-aligned plot

everything = mv.videograms() + my_list      # concatenates into one flat MgList
everything.as_figure(title='My Video').show()
```

## Custom titles

Most, though not all, of the plotting methods take a `title`:

```python
mv.motionplots(title='My Video - Motion')
mv.audio.spectrogram(title='My Video - Spectrogram')
```
