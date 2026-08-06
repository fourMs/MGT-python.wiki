For complete documentation see [Working with Results](https://fourms.github.io/MGT-python/user-guide/results/) on the docs site.

---

Analysis methods return one of three result types:

- `MgFigure` — wraps a Matplotlib figure with its raw data (`figure`, `figure_type`, `data`, `image`, `layers`)
- `MgImage` — wraps a saved image file (`filename`, `of`, `fex`)
- `MgList` — ordered collection; supports indexing, `len()`, `show()`, `+=`, `+`, and `as_figure()`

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
