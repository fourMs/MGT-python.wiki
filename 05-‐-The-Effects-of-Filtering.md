A camera never records a perfectly still image. Sensor noise makes every pixel flicker
a little, even in a video of an empty room. A threshold is the rule that says "ignore changes
smaller than this", so that the flicker does not count as dance. A threshold set too low lets
the noise into the measurements. A threshold set too high removes quiet motion along with the
noise.

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes), in particular the motion video and the motiongram. [Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names) on the documentation site says which motiongram is which.

When working with the `motion` method, there is an option to [filter](https://fourms.github.io/MGT-python/musicalgestures/_filter/#musicalgestures._filter.filter_frame) the video frames _after_ calculating the absolute difference between subsequent frames. The method itself is listed on [Video Analysis](04-‐-Video‐based-Processes).

The [threshold filter](https://en.wikipedia.org/wiki/Thresholding_(image_processing)) "removes" pixels (i.e. turns them to black) if their luminosity is under a defined threshold. In MGT-python the `threshold` parameter works in a normalised space: 0 to 1 for 0% and 100% respectively, where 100% means white.

The threshold value decides how much motion is extracted. How the threshold and other video features change the look of a motiongram is evaluated in Jensenius (2012). A few examples follow.

> **The examples below are about the picture.** What the threshold costs a
> *measurement* has been measured separately. The test used 345 clips of everyday
> sound-producing actions, each an event embedded in stillness, scored by how far the
> action stands above the lead-in it interrupts. No threshold *improves* the separation.
> More clips lose contrast than gain it at every step. At the lower thresholds this is
> not by chance (202 of 345 at the `threshold=0.05` default, sign test p = 0.002).
> The median cost at that default is 0.2%, against a per-clip spread of 0.39 to 2.66.
> The direction is real but small against the spread. The value that makes a motiongram
> legible therefore costs very little in machine analysis of this kind of material.
> Use `threshold=0.0` for the untouched signal.
>
> At `threshold=0.2` the direction stops being significant (187 of 345,
> p = 0.13), so heavier filtering is not reliably worse either. It stops doing
> anything consistent.
>
> The test scores a single criterion, and a threshold could cost nothing on it while
> costing something that has not been measured. The estimate also depended on sample
> size: 6 clips showed no effect, 23 gave 1.2%, 83 gave 0.4% and 345 gave 0.2%.
> The corpus is heavy-tailed, and the small samples were confidently wrong.
>
> **A threshold also moves time markers.** Any time marker computed from the same series,
> such as an onset, shifts with the threshold. Scored at each threshold's own onset,
> the loss above reads as 23%. With the boundary held still it is 9%. The difference
> comes from the onset shifting under the threshold and dragging frames across the
> boundary the statistic is measured against. The same happens with other signals
> than motion.


## Example 1 | `threshold=0`

Without a threshold, much of the background noise is visible in the motiongrams, including traces of keyframes if the video file has been compressed.

```python
source = musicalgestures.MgVideo('/path/to/source/video.avi', starttime=5, endtime=10, skip=0, contrast=100, brightness=20)
motiongrams = source.motiongrams(threshold=0.0)
```

The clip is 5 s long, 125 frames, fewer than the video is wide, so here the x-motiongram is
the wide picture and the y-motiongram the tall one.

|![x-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/filtering_nofilter_mgx.png)|
|:-:|
|![y-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/filtering_nofilter_mgy.png)|
|*x-motiongram (upper) and y-motiongram (lower), no threshold filter*|

## Example 2 | `threshold=0.02`

A small threshold (0.02 here) removes most of the noise.

|![x-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/filtering_filter02_mgx.png)|
|:-:|
|![y-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/filtering_filter02_mgy.png)|
|*x-motiongram (upper) and y-motiongram (lower), 2% threshold filter*|

## Example 3 | `threshold=0.1`

A moderate threshold such as 0.1 works well for many types of video. (The `MgVideo` default is 0.05.)

|![x-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/filtering_filter10_mgx.png)|
|:-:|
|![y-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/filtering_filter10_mgy.png)|
|*x-motiongram (upper) and y-motiongram (lower), 10% threshold filter*|

## Example 4 | `threshold=0.5`

A high value such as 0.5 removes much of the content, but may help with very noisy videos.


|![x-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/filtering_filter50_mgx.png)|
|:-:|
|![y-motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/filtering_filter50_mgy.png)|
|*x-motiongram (upper) and y-motiongram (lower), 50% threshold filter*|

The default value (0.05) often works, but testing a few thresholds on the material at hand may give a better result.

## The `filtertype` options

`threshold` decides how much change counts, and `filtertype` decides what happens to the pixels afterwards.

- `'Regular'` (default) zeroes the pixels below the threshold and then applies a median filter, which removes salt-and-pepper speckle while keeping the grey levels of what remains.
- `'Binary'` turns the pixels that pass the threshold white and median-filters the result, so the picture answers "did anything move here" with yes or no.
- `'Blob'` applies erosion, which eats away small isolated specks so that only larger connected regions survive.

The median and erosion kernels are set with `kernel_size`. See [`_filter`](https://fourms.github.io/MGT-python/musicalgestures/_filter/) for the exact semantics.

![One frame difference of dancer.avi and the result of the three filter types at the same threshold: Regular keeps grey levels, Binary gives white regions, Blob erodes small specks](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_filtertypes.png)

*The same frame difference passed through `filter_frame()` with `filtertype='Regular'`, `'Binary'` and `'Blob'`.*

## What `threshold` actually gates

`threshold` gates the frame difference. A pixel whose change since the previous frame is
below the threshold contributes nothing, whatever the picture's own brightness there. The
same semantics hold on both processing paths, so the number means the same thing wherever it
is set. `filtertype='Binary'` keeps its separate meaning of all-or-nothing per pixel.

Quantity-of-motion numbers produced by releases before 1.19.0 are not comparable with current
output. On typical full-length recordings, most of that signal was ungated sensor noise.
Recompute such numbers before combining them with current output in one analysis.
---

## Letting the recording choose the threshold

A fixed threshold is applied in the same way to all recordings. That works while the material
is uniform, and fails when two recordings have different noise. On a corpus of
six dance recordings, the same `threshold=0.05` lit 0.52 times the area the dancers
covered in one and 1.90 times it in another. The same number was too tight for one
recording and too loose for the other.

[`noise_floor`](https://fourms.github.io/MGT-python/musicalgestures/_noisefloor/) measures
the noise floor of each recording. The [room plate](https://fourms.github.io/MGT-python/musicalgestures/_plate/)
says which pixels have nobody in front of them, and whatever their frame-to-frame difference
shows, nothing there moved. The gate is a quantile of that distribution, so the parameter
is a false-positive rate and not a brightness.

```python
import musicalgestures as mg

floor = mg.frame_difference_floor("session.mp4")     # grey levels, 0-255
floor = mg.motion_vector_floor("session.mp4")        # pixels of displacement
```

Both return a dict with `threshold`, `refused`, `reason` and `foreground_kept`. The last
is how much of the moving part the gate would leave standing, which is the cost of accepting it.

![Frame differences where the room is empty and where the dancer is, the gate measured from the empty room, and one frame difference before and after the gate](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_noise_floor.png)

### It is allowed to say no

A detector with no way to decline will invent an answer. Otsu's method splits pure noise and
reports a threshold that looks exactly like a real one. The noise floor functions therefore refuse
when there are too few samples, and when the gate would keep almost none of the moving part,
as after a camera move, a light change or in a recording with nothing in it. A refusal carries
`threshold: None`, so there is nothing to use by mistake.

### Which one to use

Equalising the false-positive rate makes maps and pictures comparable across recordings.
It does not make magnitudes comparable: every recording ends up at its own operating
point. Comparing quantity of motion across sessions is therefore *easier* with one fixed
threshold and harder with a measured one. We keep both for that reason:

- comparing magnitudes across recordings → one fixed `threshold` everywhere
- comparing pictures, maps, or where motion happened → a measured floor per recording

Motion vectors have one further detail. H.264 codes to quarter-pel, so 0.25 is the smallest
non-zero displacement the format can express, and a gate at or below 0.25 px removes nothing.

---

## Chronophotography: one function, two readings

`multishot()` puts many moments of a recording into one picture, chosen in one of two
ways. The deprecated name `stroboscope()` gives the evenly sampled reading and is removed
at 2.0.

| | default | evenly sampled |
|---|---|---|
| frame choice | spatial separation | `select='even'` |
| background | median `room_plate` | `background='average'` |
| time cue | none | `colorize=True` |

Even sampling is what makes two bodies land in the same place, and a mean average
background keeps a faint ghost of everyone who crossed, which a median plate removes.
We chose the defaults for these reasons. Even spacing still answers a real question, and the
time tint belongs with it. It shows how a body looked at regular instants, the Muybridge reading
(Muybridge, 1955), whereas the default shows where it went.

Both assume a performer who moves through space. On a seated musician they return moving limbs
stacked in one place, because a static torso becomes part of the background and separation
has nothing to separate. The picture then reflects the recording and is not a fault.

**A note on segmentation.** `segmenter='auto'` uses MediaPipe when it is installed, which is
the better mask where figure and ground are close in brightness. It masks only what the pose
detector finds. A small dark figure against a dark background is often not detected
at all, and the segmenter then falls back to the plate and says so.

![Multishot of the bundled dancer example, frames chosen by spatial separation](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_multishot.png)

![Multishot of the bundled dancer example, evenly sampled](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/stroboscope.png)

## See also

- [`_filter`](https://fourms.github.io/MGT-python/musicalgestures/_filter/) and [`_motionvideo`](https://fourms.github.io/MGT-python/musicalgestures/_motionvideo/) on the documentation site: exact filter semantics and defaults

## References

- Jensenius, A. R. (2012). Evaluating How Different Video Features Influence the Visual Quality of Resultant Motiongrams. *Proceedings of the Sound and Music Computing Conference*, 467–472. http://urn.nb.no/URN:NBN:no-31294
- Muybridge, E. J. (1955). *The Human Figure in Motion*. New York: Dover Publications.
