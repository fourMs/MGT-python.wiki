For exact filter semantics and defaults see [`_filter`](https://fourms.github.io/MGT-python/musicalgestures/_filter/) and [`_motionvideo`](https://fourms.github.io/MGT-python/musicalgestures/_motionvideo/) on the docs site. This page is worked visual examples of what the threshold does.

---

When working with the `motion` method, there is an option to [filter](https://fourms.github.io/MGT-python/musicalgestures/_filter/#filter_frame) the video frames _after_ calculating the absolute difference between subsequent frames. The method itself is listed on [Video Analysis](4-‐-Video‐based-Processes).

The [threshold filter](https://en.wikipedia.org/wiki/Thresholding_(image_processing)) "removes" pixels (i.e. turns them to black) if their luminosity is under a defined threshold. In MGT-python the `threshold` parameter works in a normalised space: 0 to 1 for 0% and 100% respectively, where 100% means white.

Finding the right threshold value is crucial for accurate motion extraction. A few examples follow.

## Example 1 | `threshold=0`

Here is an example of extracting the motion without any threshold. This will result in a result in which much of the background noise will be visible, including traces of keyframes if the video file has been compressed.

```python
source = musicalgestures.MgVideo('/path/to/source/video.avi', starttime=5, endtime=10, skip=0, contrast=100, brightness=20)
motiongrams = source.motiongrams(threshold=0.0)
```

|![Vertical motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/wiki_pics/filtering_nofilter_mgx.png)|
|:-:|
|![Horizontal motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/wiki_pics/filtering_nofilter_mgy.png)|
|*Vertical (upper) and horizontal (lower) motiongrams, no threshold filter*|

## Example 2 | `threshold=0.02`

Adding just a little bit of thresholding (0.02 here) will drastically improve the final result.

|![Vertical motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/wiki_pics/filtering_filter02_mgx.png)|
|:-:|
|![Horizontal motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/wiki_pics/filtering_filter02_mgy.png)|
|*Vertical (upper) and horizontal (lower) motiongrams, 2% threshold filter*|

## Example 3 | `threshold=0.1`

A moderate threshold such as 0.1 generally works well for many types of videos. (The `MgVideo` default is 0.05.)

|![Vertical motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/wiki_pics/filtering_filter10_mgx.png)|
|:-:|
|![Horizontal motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/wiki_pics/filtering_filter10_mgy.png)|
|*Vertical (upper) and horizontal (lower) motiongrams, 10% threshold filter*|

## Example 4 | `threshold=0.5`

A more extreme value (for example 0.5) will remove quite a lot of the content, but may be useful in some cases with very noisy videos.


|![Vertical motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/wiki_pics/filtering_filter50_mgx.png)|
|:-:|
|![Horizontal motiongram](https://raw.githubusercontent.com/fourMs/MGT-python/master/wiki_pics/filtering_filter50_mgy.png)|
|*Vertical (upper) and horizontal (lower) motiongrams, 50% threshold filter*|

As the above examples have shown, choosing the threshold value is important for the final output result. While it often works to use the default value (0.05), you may improve the result by testing different thresholds.
