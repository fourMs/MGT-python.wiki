## Preprocessing modules

It is often useful to prepare your videos before analysis. Maybe you don't want to work on the entire video, or you want to compensate for a slightly tilted camera, perhaps improve contrast or something else. You can do these right when you load your video in an `MgObject`.
There are six types of preprocessing steps (listed in order of execution):

- trim: Trim contents of the video based on `starttime` and `endtime`.
- skip: Skip every n frames, where n is determined by `skip`.
- rotate: Rotate the video by an angle determined by `rotate`.
- cb: Adjust contrast and brightness of the video, where `contrast` and `brightness` are the level of adjustment in percentages (meaning `contrast=0` will not apply any change). both values range from `-100` to `100`.
- crop: Crop frames in video. If `crop='auto'` the module will attempt to find the area of motion, if `crop='manual'` we can draw the cropping rectangle over the first frame.
- grayscale: Convert the video to grayscale with specifying `color=False`. This will also cause all further processes called on the MgObject to function in grayscale mode.

### Trimming
You can trim the duration of the video like this:
```python
# the numbers used for starttime and endtime represent time from the video's timeline in seconds
trimmed = musicalgestures.MgObject('/path/to/video.mp4', starttime=5, endtime=15) # take the video content between the 5th and 15th seconds of the timeline
trimmed.show() # view the result
```

### Skipping
In order to save time, skipping every other frame, or more, in the analysis can give you a faster analysis while still getting an idea of the motion. You can for example set this by adding `skip=2`, to skip two frames before including a frame in the analysis, then skipping two again.
```python
shrunken = musicalgestures.MgObject('/path/to/video.mp4', skip=2)
shrunken.show() # view the result
```

### Rotating

Sometimes source videos are recorded with a slightly off horizon, or with the camera mounted sideways, therefore it is desirable to rotate the video by a few (or more) degrees. We can do this by simply specifying the angle we want to rotate with for the `rotate` parameter of our MgObject:
```python
# rotate by 90 degrees
rotated = musicalgestures.MgObject('/path/to/video.mp4', rotate=90)
rotated.show()
# or just a little bit...
rotated_a_bit = musicalgestures.MgObject('/path/to/video.mp4', rotate=5.31)
rotated_a_bit.show()
```

### Adjusting contrast and brightness

During preprocessing you can also add (or remove) some contrast and brightness of your video.
```python
brighter = musicalgestures.MgObject('/path/to/video.mp4', contrast=100, brightness=20) # added +100 contrast and +20 brightness (0 means unchanged)
brighter.show()
```

