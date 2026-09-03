This chapter covers three things added in 1.31.0 and after, all from a study in which a painter
painted live to music: an eye tracker on the video's clock, events of one stream tested against
events of another, and the painting measured as a time series. Each is general; the painting is
only the case it was built on.

## The eye tracker on the video's clock

Pupil Labs Neon glasses give a scene video, gaze at 200 Hz, pupil size, blinks, fixations,
saccades and an inertial unit, exported by Pupil Cloud with absolute nanosecond timestamps. The
toolbox's rule is that everything lives on the video's frame clock, so `eyetracking()` reads the
export and places the video on the recording clock by the *event* it starts at:

```python
import musicalgestures as mg
v = mg.MgVideo("scene_music.mp4")
frames = v.eyetracking("pupil_cloud_export/", start="Music begins")
v.gazegrams()             # where she looked per second, laid out like the motiongrams
v.eyetracking_timeline()  # gaze velocity, fixation/blink rates, pupil, head rotation
```

The frame table has one row per frame --- gaze position and angular velocity, event flags with
the export's ids, pupil size masked around blinks, head rotation and orientation --- and sits
beside `motion()`'s table without further work. A *gazegram* is a histogram of gaze position per
second drawn with time across: the gaze counterpart of a motiongram, and read against one it shows
looking and moving on the same width. `head_turns()` gives the spans where the head is turned away
from what the wearer has been facing, from the IMU yaw against a running median.

Two things the data do not say: gaze during a blink is the tracker's guess and is set to missing;
and the Cloud face detector's boxes are read but not interpreted. On the concert this was written
for they fired on the abstract painting more often than on people.

## Events against events

Envelopes correlate; events *coincide* or *avoid*. `event_alignment(events, reference, duration)`
measures how far each event of one stream falls from the nearest event of another and compares it
with references placed at random over the recording, returning a verdict --- attract, avoid or
chance --- and the signed lag of the nearest reference, which says who came first.

```python
from musicalgestures import event_alignment
a = event_alignment(stroke_onsets, note_onsets, duration_s=v.duration)
a.verdict, a.median_nearest_s, a.surrogate_median_s, a.frac_reference_first
```

On the painter--pianist session, strokes avoided note onsets in a free improvisation (she painted
in the piano's silences), sat at chance when she led, and coincided with notes when the pianist
led. `cross_recurrence()` is the envelope-level companion, with its determinism and diagonal
profile checked against circular-shift surrogates.

## The painting as a time series

`painting()` follows the work instead of the performer. From a fixed crop of the canvas it takes
one hand-free median frame per second and measures painted share and coverage, chromatic share,
the hue histogram drawn as a *colourgram*, warm and cool shares, edge density, and the
composition (paint centre and spread, left--right symmetry, edge orientation and anisotropy), with
a dominant-colour palette per minute.

```python
canvas = mg.MgVideo("part1_canvas.mp4")
canvas.painting(reference_s=5)
canvas.painting          # one row per second
canvas.colourgram_image
```

On three takes of the same painter, the palette hardly changed while the amount of structure
tracked who was leading: added under a free or a pianist-led take, removed under a painter-led
one. The canvas must be fixed in the frame; a head camera needs rectification first.

The reference pages are `_pupillabs`, `_events` and `_canvas` on the
[documentation site](https://fourms.github.io/MGT-python/).
