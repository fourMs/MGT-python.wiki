Frame differencing computes displacement that an inter-frame codec has already computed
in order to compress the file. Reading these vectors back costs about as much as reading the
file, which makes it a cheap way to get a first look at hours of archive video.

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes) for quantity of motion and motiongrams ([Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names) says which motiongram is which).

## The overview and the motionscape

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/session.mp4')
mv.motionvectoroverview()   # one sheet: spatial, temporal and spatio-temporal
mv.motionscape()            # the same motion at every timescale
```

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motionvectoroverview.png" width="560" alt="Motion-vector overview sheet of the bundled dancer example">

*`motionvectoroverview()` on the bundled `dancer.avi`: the amount map draws the arc the arms swept around a body that never moved its feet, and the motiongrams carry the same dance in the classic orientations. The y-motiongram (the panel titled horizontal, after its picture) holds the arm oscillations, since this dance is up-and-down motion, and the x-motiongram (titled vertical) runs time downward.*

<img src="https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_motionscape.png" width="560" alt="Motionscape of the bundled dancer example">

*`motionscape()` on the same recording, quantity of motion at every timescale as a triangle after Craig Sapp's keyscapes. Bright columns at the base are single bursts, the dark mass around 0.7–0.8 minutes is stillness long enough to survive widening windows, and the arches show where neighbouring episodes merge.*

In the overview's direction panel, hue is the bearing, value is how much motion there was,
and saturation is directional coherence, meaning how consistently that part of the room moved
one way. Grey means the region moved, but not in any one direction, which describes most of a
room during improvisation. Coherence is under-sampled above about 1.5 Hz on 50 fps footage,
since P-frames arrive at roughly a quarter of the frame rate. That suits a body crossing a
room but not a shaking hand.

The motionscape answers a question the flat curve cannot. At what scale does this recording
stop looking like one thing? Evenly continuous material is flat all the way up. Busy patches
separated by quiet stay separate at the base and merge into one mass higher up, and the
height at which they merge is the length of the structure joining them. A row is only as
wide as the number of places a window of that length can sit, so the narrowing of the triangle
carries information and is not a frame.

## Cost and limits

On a 100-minute 1920x1080 recording, decoding takes 2.2 s per 6000 frames and
decoding *with* the vectors 2.7 s. A whole session thus takes about 5 minutes, against
roughly 24 for the same views computed one at a time, and far more for
differencing the pixels. Resolution barely affects the agreement with frame differencing
(r ≈ 0.73 at 320 wide, 0.81 at 1920). Higher frame rates help, and heavier compression does
not hurt.

The method has three limits:

- **Filter by picture type, or the signal is much worse than the codec is offering.** Against
  exact quantity of motion the magnitude correlates at r = 0.87 on P-frames alone and 0.54
  once B-frames are pooled in, because a B-frame's vectors point both ways over varying
  temporal distances. The functions here do this filtering.
- **Codec decides whether it works at all.** FFmpeg exports motion vectors for H.264 and
  MPEG-4 Part 2 and, in current builds, for nothing else. HEVC and VP9 decode perfectly and
  return *zero* vectors. Intra-only formats, such as the MJPEG in many `.avi` files, carry
  no vectors either. Convert to an H.264 source first to see them. `motionvectordata()`
  gives a warning in these cases, since zeros would read as stillness.
- **The vectors show what the encoder chose.** On a region with no detail every candidate
  vector predicts equally well, so the encoder copies whatever its neighbours used. Wherever
  the picture is flat, the field is inherited and not observed. The agreement with frame
  differencing falls in windows with little motion (median r = 0.86
  where there is motion, 0.57 where there is not).

## Which files work, measured

One 120 s window of dancing was re-encoded in the ways listed below, and the vectors were
compared against the frame difference of the same file (r on P-frames):

| codec | r | vectors |
|---|---|---|
| H.264 | 0.82 | yes |
| MPEG-4 Part 2 | 0.72 | yes |
| HEVC, VP9 | – | none exported |
| MJPEG | – | none (intra-only) |

The values of r depend on the recording, its motion and the encoder settings, and the order of the two codecs can change between clips, as the figure below shows for the short `dancer.avi`. Which codecs carry vectors does not change.

![The dancer's quantity of motion from frame differencing against the motion-vector magnitude for the same dance in five codecs, with a correlation for the two codecs that carry vectors](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_motionvector_codecs.png)

*The bundled dancer.avi re-encoded in each codec. H.264 and MPEG-4 Part 2 carry vectors, and HEVC, VP9 and MJPEG return none. The correlations belong to this one short clip.*

| width | r | vector cost | frame-difference cost |
|---|---|---|---|
| 320 | 0.73 | 0.12 s | 1.11 s |
| 640 | 0.82 | 0.24 s | 2.21 s |
| 1280 | 0.80 | 0.88 s | 5.60 s |
| 1920 | 0.81 | 1.97 s | 11.57 s |

| fps | r | r against the 1920 source |
|---|---|---|
| 12 | 0.72 | 0.50 |
| 25 | 0.82 | 0.45 |
| 50 | 0.89 | 0.72 |

| CRF | 18 | 23 | 30 | 38 |
|---|---|---|---|---|
| r | 0.75 | 0.82 | 0.84 | 0.81 |

The vectors are computed on macroblocks, so the cost scales with area but the agreement does
not. More P-frames mean more of the signal, so a higher frame rate helps. Heavier compression
is if anything better. At high quality the encoder subdivides finely and spends vectors on
detail that is not motion, while at low quality it keeps large blocks that track the body.
A compressed proxy file is therefore no handicap. Across the sweep the vectors ran 5 to 25 times faster than
differencing the same file, and pooling all picture types gave r between 0.01 and 0.53
against 0.72 to 0.89 on P-frames alone.

Reading vectors as data requires PyAV (`pip install musicalgestures[motionvectors]`). Drawing
them with `motionvectors()` needs only FFmpeg.

![The bundled dancer with the motion vectors drawn over the video as a grid of short arrows](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/motionvectors.gif)

*motionvectors on the bundled dancer.avi.*

## See also

- [Video-based Processes](04-‐-Video‐based-Processes): the pictures computed from the pixels
- [Motion vectors](https://fourms.github.io/MGT-python/user-guide/video-analysis/#motion-vectors) on the documentation site: every motion-vector method with a snippet and what it returns
