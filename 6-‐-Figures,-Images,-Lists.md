Every analysis hands something back: a picture, a video, or a plot. This page is about
what those returned things are and how to show, save and combine them, including the
naming rule that lets you find a result again later on the object you made it from.

Analysis methods return one of three result types:

- `MgFigure`: wraps a Matplotlib figure with its raw data (`figure`, `figure_type`, `data`, `image`, `layers`)
- `MgImage`: wraps a saved image file (`filename`, `of`, `fex`)
- `MgList`: ordered collection; supports indexing, `len()`, `show()`, `+=`, `+`, and `as_figure()`

## Showing a result

Result objects do not render themselves as the last expression of a notebook cell. Call `show()` to display one, which keeps a single, predictable display and avoids duplicate output. If you need an HTML snippet programmatically, `MgImage` and `MgFigure` provide it via `to_html()`.

## MgFigure: a plot together with its data

`MgFigure` wraps a Matplotlib figure alongside the data used to draw it, so you can display, inspect and reuse it:

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')
spectrogram = mv.audio.spectrogram()

spectrogram.show()              # display the figure
spectrogram.figure              # the underlying matplotlib.pyplot.Figure object
print(spectrogram)              # MgFigure(figure_type='audio.spectrogram')
print(spectrogram.data.keys()) # dict_keys(['hop_size', 'sr', 'of', 'S', 'length'])
print(spectrogram.image)       # MgImage pointing to the saved PNG
```

`figure_type` identifies what kind of figure it is. `data` holds the raw arrays needed to reconstruct or reuse the figure. `layers` contains any child figures when the `MgFigure` is itself a composition.

## MgImage: a saved picture

`MgImage` is a lightweight wrapper around an image file on disk. Methods that return still images—`average()`, `motionplots()`, `grid()`, `motiongrams()[0]`—return one.

```python
img = mg.MgImage('path/to/image.png')
img.show()
print(img.filename)   # path/to/image.png
print(img.of)         # path/to/image  (no extension)
print(img.fex)        # .png
```

## MgList: several results at once

`MgList` is an ordered collection of `MgFigure`, `MgImage` or other `MgList` objects. Methods that produce more than one output return one, so `motiongrams()` and `videograms()` both do:

```python
motiongrams = mv.motiongrams()
motiongrams[0].show()   # x-motiongram
motiongrams[1].show()   # y-motiongram
```

You can also build one yourself, and standard list operations work as expected:

```python
spectrogram = mv.audio.spectrogram()
tempogram   = mv.audio.tempogram()
my_list = mg.MgList(spectrogram, tempogram)

print(len(my_list))     # 2
print(my_list[1])       # MgFigure(figure_type='audio.tempogram')
my_list.show()          # calls show() on each item in order

my_list += mv.audio.descriptors()             # append a single item
combined = my_list + mg.MgList(spectrogram)   # concatenate two MgLists
```

## Results are also kept on the object

A method returns its result and also stores it on the video, under a name that
says what it is: `_video`, `_image`, `_figure` or `_audio`.

```python
mv.motion()
mv.motion_video        # the MgVideo the call produced
mv.motion_plot_image   # and the plot it drew on the way
```

One call often stores several results, since a method that renders a motion
video also draws the motiongrams and the plot on its way through.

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

The gram names follow the position axis each gram keeps, which also names the
motion it shows. The x-motiongram keeps horizontal position, shows sideways
travel, and is the tall picture with time running downward. The y-motiongram
keeps vertical position, shows rising and falling, and is the wide picture with
time running rightward. If you find the pictures easier to name than the axes,
`show()` also accepts the orientation keys `mgh` and `mgv`.

## Collecting and stacking results

`MgList.as_figure()` stacks the collection into a single time-aligned figure,
with the first element at the top and the last at the bottom:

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

Since every method returns its result object, calls such as
`mv.motionvideo().history().show()` can be strung together into one line,
described on [Chaining](7-‐-Chaining).

## Reference

- [Working with Results](https://fourms.github.io/MGT-python/user-guide/results/) on the documentation site: the reference for this chapter, with every stored attribute
