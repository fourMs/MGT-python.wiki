For complete documentation see [Working with Results](https://fourms.github.io/MGT-python/user-guide/results/) on the docs site.

---

Every analysis hands something back: a picture, a video, or a plot. This page is about
what those returned things are and how to show, save and combine them—including the
naming rule that lets you find a result again later on the object you made it from.

Analysis methods return one of three result types:

- `MgFigure`—wraps a Matplotlib figure with its raw data (`figure`, `figure_type`, `data`, `image`, `layers`)
- `MgImage`—wraps a saved image file (`filename`, `of`, `fex`)
- `MgList`—ordered collection; supports indexing, `len()`, `show()`, `+=`, `+`, and `as_figure()`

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

The naming convention: an attribute says what it holds and ends with its type,
so a motiongram picture is `motiongram_x_image`, a plot is
`motion_plot_image`, and the average frame `pixelarray()` computes is stored
as `frameaverage_image`. A handful of shorter names from earlier releases
still resolve as deprecated aliases and disappear at 2.0; if a warning names
one, switch to the name it points at.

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
