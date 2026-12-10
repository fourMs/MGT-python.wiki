Three tools came out of a study in which a painter painted live to music. They put an eye
tracker on the video's clock, test the events of one stream against those of another, and measure
the painting as a time series. All three are general, and the painting is the case they were
built on.

Prerequisites: [02 Loading and showing videos](02-‐-Loading-and-showing-videos), [04 Video-based Processes](04-‐-Video‐based-Processes) and [11 Pulse, Cycles and Alignment](11-‐-Pulse,-Cycles-and-Alignment) for events and onsets.

## The eye tracker on the video's clock

Pupil Labs Neon glasses give a scene video, gaze at 200 Hz, pupil size, blinks, fixations,
saccades and an inertial unit, exported by Pupil Cloud with absolute nanosecond timestamps. None
of that is on the clock of the video to be analysed. In the toolbox, everything lives on the
video's frame clock, so `eyetracking()` reads the export and places the video on the recording
clock by the *event* it starts at:

```python
import musicalgestures as mg
v = mg.MgVideo("scene_music.mp4")                      # a cut of the scene camera
frames = v.eyetracking("pupil_cloud_export/", start="Music begins")
v.gazegrams()             # where the wearer looked per second, laid out like the motiongrams
v.eyetracking_timeline()  # gaze velocity, fixation and blink rates, pupil, head rotation
```

The frame table has one row per frame (gaze position and angular velocity, event flags with the
export's ids, pupil size, head rotation and orientation) and sits beside `motion()`'s table
without further work. A *gazegram* is a histogram of gaze position per second drawn with time
across. It is the gaze counterpart of a motiongram, drawn in the same x and y orientations ([Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names)), and the two side by side show looking and
moving on the same width.

![Gazegrams of a synthetic gaze, in the y and x orientations, above the matching motiongrams of the dancer](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_gazegram_motiongram.png)

*gazegram next to the motiongram. There is no eye-tracking data in the examples, so the gaze is synthetic: fixations placed on the fastest-moving part of the dancer, written as a Pupil Cloud export and read by eyetracking.*

![The eyetracking_timeline figure for a synthetic export: gaze velocity, fixation and blink rates, pupil size and head rotation](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_eyetracking_timeline.png)

*eyetracking_timeline on the same synthetic export. Every value is synthetic.*

`head_turns()` gives the spans where the head is turned away from what the wearer has been facing.
It compares the IMU yaw with a 60 s running median, because an absolute heading means little to a
wearer whose "straight ahead" is wherever the work is. The spans are not attributed, and the scene
video shows what was looked at.

Gaze during a blink is the tracker's guess and is set to missing, and pupil size is masked
around blinks. The Cloud face detector's boxes are read but not interpreted. In the concert the
tool was built for, they fired on the abstract painting more often than on people.

## Events against events

Envelopes correlate, while events *coincide* or *avoid*. `event_alignment(events, reference, duration)`
measures how far each event of one stream falls from the nearest event of another, and on which
side, and compares it with references placed at random over the recording. It returns a verdict
(attract, avoid or chance) and the signed lag of the nearest reference, which says who came first.

```python
from musicalgestures import event_alignment
a = event_alignment(stroke_onsets, note_onsets, duration_s=v.duration)
a.verdict, a.median_nearest_s, a.surrogate_median_s, a.frac_reference_first
```

Both directions of departure from chance are findings. On the painter–pianist session, strokes
avoided note onsets in a free improvisation (painting in the piano's silences), sat at chance
when the painter led, and coincided with notes when the pianist led: three takes that no envelope
correlation had separated. `cross_recurrence()` is the envelope-level companion. Its recurrence
rate, determinism and diagonal profile are checked against circular-shift surrogates, so that two
smooth series are not mistaken for a coordinated pair.

![Two synthetic event streams, their median distance to the nearest reference against random references, and their cross-correlation by lag](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/event_alignment.png)

![Note onsets from the pianist's sound and motion peaks from the video, with their median distance to the nearest reference against random references, and their cross-correlation by lag](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_events_pianist.png)

*The same two functions on events derived from the bundled pianist.avi: note onsets from the sound as the reference and peaks of the quantity of motion as the events.*

## The painting as a time series

The other tools follow the performer, and `painting()` follows the work. From a fixed crop of
the canvas it takes one frame per second, with the painter's hand removed by a temporal median. It
measures painted share and coverage, chromatic share, the hue histogram drawn as a *colourgram*
(the painting's own gram), warm and cool shares, and edge density as structural detail. For the
composition it measures paint centre and spread, left–right symmetry, edge orientation and
anisotropy. Per minute, it gives the dominant colours.

```python
canvas = mg.MgVideo("part1_canvas.mp4")
canvas.painting(reference_s=5)   # the first 5 s are the initial canvas
canvas.painting                  # one row per second
canvas.colourgram_image
```

![Three frames of a synthetic canvas video above the colourgram and the painting measures that painting returns for it](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_painting.png)

*painting on a synthetic canvas video in which strokes accumulate, warm hues first and cool hues later. There is no canvas recording in the examples.*

On three takes of the same painter, the palette hardly changed while the amount of structure
tracked who was leading. Structure was added under a free or a pianist-led take and removed
under a painter-led one. The canvas must be fixed in the frame. A head camera needs rectification
first, which the toolbox does not do.

## Reference

- [Eye Tracking, Events and the Canvas](https://fourms.github.io/MGT-python/user-guide/eye-tracking-events-canvas/) on the documentation site: the columns, keys and standalone functions
- `_pupillabs`, `_events` and `_canvas` in the [API reference](https://fourms.github.io/MGT-python/MODULES/)
