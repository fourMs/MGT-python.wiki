Every analysis hands something back: a picture, a video, or a plot. The returned objects
can be shown, saved and combined, and each is also stored under a fixed name on the object
it was made from.

Prerequisites: [02 Loading and showing videos](02-‐-Loading-and-showing-videos) and [04 Video-based Processes](04-‐-Video‐based-Processes). The spectrogram and tempogram in the examples are explained in [09 Audio-based Processes](09-‐-Audio‐based-Processes).

Analysis methods return one of three result types:

- `MgFigure`: wraps a Matplotlib figure with its raw data (`figure`, `figure_type`, `data`, `image`, `layers`)
- `MgImage`: wraps a saved image file (`filename`, `of`, `fex`)
- `MgList`: ordered collection; supports indexing, `len()`, `show()`, `+=`, `+`, and `as_figure()`

## Showing a result

Result objects do not render themselves as the last expression of a notebook cell. Call `show()` to display one, which keeps a single, predictable display and avoids duplicate output. For an HTML snippet in code, `MgImage` and `MgFigure` provide `to_html()`.

## MgFigure: a plot together with its data

`MgFigure` wraps a Matplotlib figure alongside the data used to draw it, so that the figure can be displayed, inspected and reused:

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

![Spectrogram of the audio of dancer.avi as the MgFigure returned by mv.audio.spectrogram() draws it: time across, frequency up, level as colour](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/spectrogram.png)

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

![Grid of nine frames of dancer.avi, the still image that grid() returns as an MgImage](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/grid.png)

## MgList: several results at once

`MgList` is an ordered collection of `MgFigure`, `MgImage` or other `MgList` objects. Methods that produce more than one output return one, so `motiongrams()` and `videograms()` both do:

```python
motiongrams = mv.motiongrams()
motiongrams[0].show()   # x-motiongram
motiongrams[1].show()   # y-motiongram
```

![The two items of the MgList that motiongrams() returns for dancer.avi: the x-motiongram, then the y-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_motiongram_list.png)

An `MgList` can also be built by hand, and standard list operations work on it:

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

![The stacked, time-aligned figure MgList builds](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/mglist_stack.png)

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

Each attribute name says what it holds and ends with its type. A motiongram
picture is `motiongram_x_image`, a plot is `motion_plot_image`, and the average
frame `pixelarray()` computes is stored as `frameaverage_image`. A handful of
shorter names still resolve as deprecated aliases and disappear at 2.0. If a
warning names one, switch to the name it points at.

The gram names follow the position axis each gram keeps. The x-motiongram keeps
horizontal position, shows sideways travel, and has time running downward. The
y-motiongram keeps vertical position, shows up-and-down motion, and has time running
to the right. `show()` also accepts the keys `'horizontal'` and `'vertical'` and
their aliases `mgh` and `mgv`, which are named after the direction time runs in the
picture, so `'horizontal'` shows the y-motiongram. [Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names) on the documentation site
puts the names, shapes, file suffixes and keys in one table.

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

![Motion plots of dancer.avi with the title My Video - Motion set through the title argument](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_motion_plots_title.png)

## Chaining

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

![History video of dancer.avi, the result of motionvideo().history(): the motion video with a fading trail of the preceding frames behind each moving part](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/history.gif)

The basic non-chained workflow is equivalent and sometimes clearer:

```python
mv = mg.MgVideo('/path/to/video.avi', starttime=5, endtime=15, skip=3)
mv.motion()
mv.history()
mv.show(key='motion')
mv.show(key='history')
```

## Output file names

Every analysis writes files, and after an afternoon of work a folder can hold dozens.
Two parameters, accepted by every analysis method, decide what each file is called and
whether a re-run replaces the old file or sits beside it:

- `target_name`: the output file path. If `None` (default), a suffix is appended to the source filename in the same directory. For example, `history` on `dance.avi` gives `dance_history.avi`.

- `overwrite`: if `True` (default), an existing file is replaced in place, so re-running a method overwrites the previous result. With `overwrite=False`, the name is silently incremented and every run is kept: `dance_history.avi` → `dance_history_0.avi` → `dance_history_1.avi`.

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')
mv.history(target_name='/output/my_history.avi', overwrite=False)   # keep every run
```

## Reference

- [Working with Results](https://fourms.github.io/MGT-python/user-guide/results/) on the documentation site: the reference for this chapter, with every stored attribute
- [Method chaining](https://fourms.github.io/MGT-python/user-guide/results/#method-chaining) and [Output file names and overwriting](https://fourms.github.io/MGT-python/user-guide/preprocessing/#output-file-names-and-overwriting) on the documentation site
