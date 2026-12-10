Annotating a recording means writing down what happens and when: this phrase starts
here, this laugh belongs to that exchange. The segmentation tools prepare that work by cutting hours into candidate pieces
and proposing where speech and laughter are. They then read the finished annotations back
in, so that a person's judgements and the measured signals can be analysed together.

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes) for quantity of motion, motiongrams and videograms, and [09 Audio-based Processes](09-‐-Audio‐based-Processes).

Hours of video defeat the usual approach. Scrubbing through a two-and-a-half-hour session
to find the interesting parts is impractical, and a motiongram ([Motiongram names](https://fourms.github.io/MGT-python/concepts/#motiongram-names)) of such a session is a thin smear.

## 1. Extract once, read many times

`extract_tracks` walks the file once and writes quantity of motion and both motiongrams (the row means of the motion frame for the y-motiongram, the column means for the x-motiongram) into preallocated memory-mapped files. One more ffmpeg pass then writes the true videograms (means of the picture) beside them. `read_columns` builds the pyramid levels it needs on first use, so any time range can then be read at any width without touching the video again. The returned dict (and `tracks.json`) carries `analysis_dir`, the folder everything landed in.

```python
from musicalgestures._tracks import extract_tracks, build_pyramid, check_tracks

extract_tracks('session.mp4')                 # writes into session_analysis/
build_pyramid('session_analysis')
check_tracks('session_analysis')
# {'preallocated': 475680, 'last_nonzero': 475679, 'marker_gaps': [], 'complete': True}
```

**Always call `check_tracks` rather than looking at file sizes.** The files are preallocated, so their length is what the run *intended*, not what it achieved. A run killed halfway leaves a full-length file of mostly zeros.

![The pianist example after one pass: quantity of motion, the videogram and the y-motiongram of the whole recording, and the same motiongram for a range read from the pyramid](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_extract_tracks.png)

*The output of extract_tracks on the bundled pianist.avi, with check_tracks in the title. The lower strip is a range read back at a finer width from the same files.*

## 2. Find where things are

```python
import soundfile as sf
from musicalgestures._voice import speech_segments
from musicalgestures._laughter import laughter_segments

y, sr = sf.read('session_audio16k.wav')
speech = speech_segments(y, sr=sr)            # where somebody is speaking
laughs = laughter_segments(y, sr=32000)       # where laughter probably is
```

Two cautions.

**Check the channels before making a file mono.** `ffmpeg -ac 1` averages them, which is right for a stereo pair and wrong for two unrelated inputs. Averaging a room microphone with a dead channel halves the level. On one recording, speech detection found 28 times less speech in the averaged file than in the room channel.

`laughter_segments` returns proposals, not findings, and its scores sit low. A threshold of 0.6 can return nothing at all from a recording full of laughing. Take the threshold from the distribution and keep the score track.

![A synthetic score track with a fixed threshold that finds no spans and a percentile threshold that finds several](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_score_threshold.png)

*A synthetic score track, since neither example holds speech or laughter. A fixed threshold above every score returns nothing, while one taken from the distribution returns the highest stretches.*

## 3. Cut motion into spans, and build the levels

```python
from musicalgestures._actions import segment_actions
from musicalgestures._hierarchy import Hierarchy

phrases = segment_actions(qom, fps, threshold=0.15, min_duration=3.0,
                          range_mode='robust', range_percentiles=(50., 99.))
h = Hierarchy(levels={'motion': phrases, 'speech': speech, 'laughter': laughs})
```

`range_percentiles=(50., 99.)` measures the range from the median up rather than from the 1st percentile. The threshold is a fraction of *motion above rest*, so the bottom of the range has to be rest, and the quietest 1% usually is not, because sensor noise and anything moving in shot put a floor under everything.

![The dancer's y-motiongram above the quantity of motion with two threshold levels, and below them the spans segment_actions returns for three settings](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_segment_actions.png)

*segment_actions on the bundled dancer.avi. The same threshold fraction gives different spans when the range starts at the lowest percentile or at the median, and a longer minimum duration merges the short spans into phrases.*

![Timeline of a whole session with its sections shaded over the videogram, the quantity of motion, the audio and the speech](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/timeline_shaded.png)

*The coarsest level of a hierarchy drawn over a whole recording session, as sections shaded behind the signals they cut.*

## 4. Export for a person

```python
from musicalgestures._annotate import to_elan

to_elan(h, 'session.mp4', 'session.eaf', nest=False,
        vocabularies={'quality': ['light', 'heavy', 'sudden', 'sustained']})
```

`nest=False` gives independent tiers. Nesting is right for a hierarchy—actions inside phrases inside parts—and wrong for layers that merely coincide, such as speech and motion. `vocabularies` gives the annotator a drop-down, which stops `ENJOYMENT`, `Enjoyment` and `enjoyment` becoming three categories.

![Three tiers of an ELAN file drawn as lanes below a y-motiongram of the pianist, next to the tier structure and the first annotation of the file as written](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_elan_export.png)

*The tiers of an exported .eaf, read back from the file and drawn as lanes below the motiongram of the bundled pianist.avi. The phrase and action tiers come from the quantity of motion at two scales and the note tier from the sound. On the right, the tier structure with nest=False and nest=True, and the first annotation of the phrase tier.*

## 5. Look at what is there

```python
from musicalgestures._views import filmstrip, concordance, tier_map
from musicalgestures._zoomview import zoomable_page

tier_map(h, duration_s, 'tiers.png')                    # where is anything to look at
filmstrip('session.mp4', 7500, 8000, n=12, hierarchy=h, out='strip.png')
concordance('session.mp4', laughs, 'laughs.png', n_cols=8)
zoomable_page('session_analysis', duration_s, 'zoom.html', hierarchy=h,
              audio='session.wav',                       # waveform + spectrogram band
              video={'videogram': vg, 'motiongram': mg})  # switchable strips
```

`concordance` puts every instance of a category side by side, which no other function in the toolbox does. Coding 183 instances one at a time, hours apart, lets a category drift.

`zoomable_page` writes a single offline HTML file. Scroll to zoom, drag to pan, `0` to reset. The picture shows a notice when the zoom goes past the data it contains. `audio=` adds a band that switches between waveform and spectrogram on the same clock. `video=` takes named (rows, time) arrays, such as a videogram and a motiongram, with a switch when there is more than one. `player=` puts the recording itself above the strips, referenced by relative name so the page still needs no server. Click the timeline to seek, and a playhead crosses all the bands. For any single video, `MgVideo.zoompage()` builds the whole page in one call, extraction and all.

![Tier map: where in a recording there is anything to look at](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/tier_map.png)

![Filmstrip of a stretch of a recording](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/filmstrip.png)

![Concordance: every instance of one category side by side](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/concordance.png)

![The zoomable page for the dancer, with the video, its videogram, the waveform and the quantity of motion](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_zoom_page.png)

### A player page for the person in the recording

The zoomable page is for an analyst. `player_page()` is for the musician or dancer who
wants to look at their own recording. It plays the video with a cursor over a spectrogram,
curves such as pitch, and a lane of annotations, and lists the annotations beside the
video as sentences. A click on a strip, curve or note jumps to its time, sections (the
pieces of a programme) are buttons, and keypoint tracks are drawn over the video as short
trails. Two takes can be played side by side (with more takes, two pickers choose the pair),
and pairs of matching times keep them at the same place in the music when the viewer clicks or presses
play.

```python
from musicalgestures import player_page, player_proxy
player_proxy('take1.mov', 'page/take1.mp4')     # a copy every browser plays
player_page('page/index.html', [dict(label='Take 1', video='take1.mp4', duration=600,
            annotations=[dict(start=42, end=43, kind='listen', text='Listen here.')])])
```

For a page meant for a student, the overlay can start off (`trails=False`), and the explanation can
fold away under a title (`description_label=`) so the video is visible on opening. Any description
or take summary longer than `fold_over`, 200 characters by default, is folded closed anyway. A research
view can sit behind its own button (a strip with `toggle=`). A motiongram strip with the
positions of tracked points drawn on it (`overlays`) reads well for a musician. In a side view of
a trombone, the slide end goes down and up as the slide goes out and in.

The page is one HTML file with everything embedded except the video, which it names by a
relative path (an absolute path is refused). Send the folder, not the page alone. This fuller
example has a section, a spectrogram strip and a pitch curve:

```python
player_page('page/index.html', [dict(
    label='Take 1', video='take1.mp4', duration=600.0,
    sections=[dict(name='Piece 1', start=10, end=200)],
    strips=[dict(name='spectrogram', image=spec, start=0, end=600)],
    curves=[dict(name='pitch', t=t, y=midi, ticks=[[48, 'C3'], [60, 'C4']])],
    annotations=[dict(start=42.0, end=43.0, kind='listen', text='Listen to this note.')])])
```

![A player page for the dancer, with keypoints on the video, a y-motiongram, wrist speed and held postures](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_player_page.png)

### A coherent display

`coherent_figure()` stacks the views a musician wants to read together on one time axis. The rows are a
constant-Q (Brown, 1991) pitch view over the instrument's range with the pitch line and the written notes as
boxes (a slip is a line outside its box), intonation per note with the ±20 cent band, tempo
relative to another recording from their alignment (`relative_tempo()`, which returns nothing
for two recordings that are not the same music), loudness relative to the recording's own
median (a phone's automatic gain makes absolute levels meaningless), a motion band and a small
tone row. The player page can draw the same pitch line and boxes on its pitch strip.

```python
from musicalgestures import cqt_rows, relative_tempo, relative_loudness, coherent_figure
c = cqt_rows(y, sr, midi_lo=38, midi_hi=79)
rows = [dict(kind='cqt', label='pitch', height=2, **c, pitch=(t, midi), boxes=score_boxes),
        dict(kind='points', label='cents', t=onsets, y=cents, band=(-20, 20), colour_by_sign=True),
        dict(kind='line', label='tempo (%)', t=rt['t'], y=100 * (rt['ratio'] - 1), ref=0)]
coherent_figure(rows, 60, 120, target_name='piece.png')
```

The row kinds and their keys are listed on [`_coherent`](https://fourms.github.io/MGT-python/musicalgestures/_coherent/).

![The dancer's music as a constant-Q spectrum and relative loudness, above a y-motiongram and the heights of the wrists, on one time axis](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/dancer_coherent.png)

### Trimming to the performance

`trim_to_performance()` cuts a recording at the start and the end only, which is what a
request for one unedited take allows. The cut runs from a lead before the first active span (a played
note) to a tail after the last, never inside speech at either end. A stream copy keeps the
original quality and starts on the last keyframe before the lead, while `precise=True` re-encodes
for an exact start. The cut points are written beside the output as JSON.

```python
from musicalgestures import trim_to_performance
trim_to_performance('take.mp4', 'take_trimmed.mp4', active=note_spans, avoid=speech_spans,
                    lead=2.0, tail=3.0)
```

![The pianist's waveform with the active spans shaded and the two cut points of trim_to_performance marked](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_trim_to_performance.png)

*The cut points trim_to_performance proposes for pianist.avi from its motion phrases, with a lead before the first span and a tail after the last.*

## 6. What in the recording is not the participant

```python
from musicalgestures._plate import room_plate, occupancy_track, restless_regions

plate, _ = room_plate('session.mp4')              # the empty room
idx, occ = occupancy_track('session.mp4', plate)  # how much of the frame is a person
mask = restless_regions(stack)                    # pixels that change regardless
```

`room_plate` takes the per-pixel median over sampled frames. A mean would keep
a faint ghost of everyone who crossed, and subtracting a ghost leaves holes shaped like
people. Occupancy then measures what quantity of motion cannot, since somebody standing still has
no motion and plenty of occupancy.

![The dancer: a frame, the room plate, their difference, and the share of the frame occupied by a person over time](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_room_plate.png)

*room_plate and occupancy_track on the bundled dancer.avi. The plate holds the room with the dancer mostly removed, and occupancy follows how much of the frame the body fills.*

`restless_regions` marks what changes whether or not anyone is there: a screen showing a
video call, a window, somebody sitting at a table. On one corpus that was 2.8 to 7.1 per
cent of all measured motion. It uses the median absolute deviation, not the range, because a screen
changes in nearly every frame while a dancer occupies a pixel only occasionally. A range marks
both alike and would mask the dancer along with the distraction.

![The room plate and where people moved](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/room_and_restless.png)

## 7. Bring somebody else's annotations in

```python
from musicalgestures._elan import read_elan_csv
from musicalgestures._alignment import align_by_audio, envelope_from_audio

theirs = read_elan_csv('their_export.csv')       # keeps which media it describes
offset, r, agree, tried = align_by_audio(their_env, our_env, fs=20.0)
```

`read_elan_csv` keeps the provenance line naming the file the times belong to, because annotations separated from that line can land silently on the wrong timeline. `align_by_audio` finds where a short recording sits inside a long one, and that offset puts them right.

![The envelope of a long recording and of a shorter, quieter and noisier recording placed at the offset align_by_audio finds](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_align_by_audio.png)

*align_by_audio locating a cut of pianist.avi inside the whole recording. The cut is a synthetic second device, a quieter copy with noise added, so that the true offset is known.*

## 8. Describe the room itself

```python
from musicalgestures._soundscape import soundscape_features
F = soundscape_features('session.mp4')     # a video is a valid input
```

`soundscape_features` computes level, spectral centroid, flatness, and ten octave bands at 1 Hz,
so they join a motion series. Run it before comparing two recordings. On one corpus, two rooms
recording the same event differed by 17–22 dB in the octave where speech lives, which no level
normalisation recovers.

![Level, spectral centroid, flatness and octave bands of the pianist recording at 1 Hz, above the quantity of motion per second](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/wiki_soundscape_features.png)

*soundscape_features on the bundled pianist.avi: the audio series at 1 Hz, with the quantity of motion per second on the same clock below.*

## What to distrust

- **File length**, for anything preallocated or still being written.
- **A threshold that looks reasonable.** Take it from the distribution and report the value.
- **An untested self-similarity matrix.** `structure_map` always produces a plausible picture, so check it against a known structure before trusting it. Its docstring carries the numbers from when it did not work.
- **An offset between two rooms that hear each other.** That is a clock offset *plus* a network latency, and the two separate. The correlation has two peaks, whose midpoint is the offset and whose separation is the round trip.

![A self-similarity matrix of a whole session with its section boundaries drawn](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/examples/structure_map.png)

*structure_map on a whole session. The matrix looks structured whether or not the structure is real, which is why it needs a check against a known structure.*

## See also

The functions of this chapter are in the [API reference](https://fourms.github.io/MGT-python/MODULES/) under `_tracks`, `_voice`, `_laughter`, `_actions`, `_hierarchy`, `_annotate`, `_views`, `_zoomview`, `_playerpage`, `_coherent` and `_trim`.

## References

- Brown, J. C. (1991). Calculation of a constant Q spectral transform. *The Journal of the Acoustical Society of America*, 89(1), 425–434. https://doi.org/10.1121/1.400476
