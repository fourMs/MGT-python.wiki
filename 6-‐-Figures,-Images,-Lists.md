For complete documentation see **[Working with Results](https://fourms.github.io/MGT-python/user-guide/results/)** on the docs site.

---

Analysis methods return one of three result types:

- `MgFigure` — wraps a Matplotlib figure with its raw data (`figure`, `figure_type`, `data`, `image`, `layers`)
- `MgImage` — wraps a saved image file (`filename`, `of`, `fex`)
- `MgList` — ordered collection; supports indexing, `len()`, `show()`, `+=`, `+`, and `as_figure()`

## Quick example

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')

spectrogram = mv.audio.spectrogram()
tempogram   = mv.audio.tempogram()
descriptors = mv.audio.descriptors()

my_list = mg.MgList(spectrogram, tempogram, descriptors)
my_list.show()                              # show each item

fig = my_list.as_figure(title='Analysis')  # stacked time-aligned plot
```

## Combining figures into a stacked plot

```python
videograms = mv.videograms()
everything = videograms + my_list
everything.as_figure(title='My Video').show()
```

## Custom titles

```python
mv.motionplots(title='My Video - Motion')
mv.audio.spectrogram(title='My Video - Spectrogram')
```
