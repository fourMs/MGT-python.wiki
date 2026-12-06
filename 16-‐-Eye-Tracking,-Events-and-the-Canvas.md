This chapter covers three things, all from a study in which a painter painted live to music:
an eye tracker on the video's clock, events of one stream tested against events of another, and
the painting measured as a time series. Each is general; the painting is only the case it was
built on.

## The eye tracker on the video's clock

Pupil Labs Neon glasses give a scene video, gaze at 200 Hz, pupil size, blinks, fixations,
saccades and an inertial unit, exported by Pupil Cloud with absolute nanosecond timestamps. None
of that is on the clock of the video you will analyse. The toolbox's rule is that everything lives
on the video's frame clock, so `eyetracking()` reads the export and places the video on the
recording clock by the *event* it starts at:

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
across: the gaze counterpart of a motiongram, and read against one it shows looking and moving on
the same width.

`head_turns()` gives the spans where the head is turned away from what the wearer has been facing:
the IMU yaw against a 60 s running median, because an absolute heading means little to a wearer
whose "straight ahead" is wherever the work is. The spans are not attributed; the scene video says
what was looked at.

Two things the data do not say. Gaze during a blink is the tracker's guess and is set to missing,
and pupil size is masked around blinks. The Cloud face detector's boxes are read but not
interpreted: on the concert this was written for, they fired on the abstract painting more often
than on people.

## Events against events

Envelopes correlate; events *coincide* or *avoid*. `event_alignment(events, reference, duration)`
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
correlation had separated. `cross_recurrence()` is the envelope-level companion, with its
recurrence rate, determinism and diagonal profile checked against circular-shift surrogates, so
that two smooth series are not mistaken for a coordinated pair.

## The painting as a time series

Every other tool follows the performer; `painting()` follows the work. From a fixed crop of the
canvas it takes one frame per second with the painter's hand removed by a temporal median, and
measures painted share and coverage, chromatic share, the hue histogram drawn as a *colourgram*
(the painting's own gram), warm and cool shares, edge density as structural detail, and the
composition: paint centre and spread, left–right symmetry, edge orientation and anisotropy. Per
minute, it gives the dominant colours.

```python
canvas = mg.MgVideo("part1_canvas.mp4")
canvas.painting(reference_s=5)   # the first 5 s are the initial canvas
canvas.painting                  # one row per second
canvas.colourgram_image
```

On three takes of the same painter, the palette hardly changed while the amount of structure
tracked who was leading: added under a free or a pianist-led take, removed under a painter-led
one. The canvas must be fixed in the frame; a head camera needs rectification first, which the
toolbox does not do.

## Reference

- [Eye Tracking, Events and the Canvas](https://fourms.github.io/MGT-python/user-guide/eye-tracking-events-canvas/) on the documentation site: the columns, keys and standalone functions
- `_pupillabs`, `_events` and `_canvas` in the [API reference](https://fourms.github.io/MGT-python/MODULES/)
