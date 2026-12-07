A video is a stack of photographs shown quickly, usually 25 to 50 of them per second.
This is what makes video analysable. Comparing one photograph with the next shows what
changed, and what changed is motion. Everything the toolbox does starts from that
comparison, so it matters how the photographs are stored, counted and compressed.

Prerequisites: none.

For researchers studying humans and human motion, a regular video recording is often the easiest, fastest, and cheapest "motion capture" solution. Most people have reasonably high-quality video cameras on their mobile phones, and professional-quality video cameras are within reach for many researchers.

Video opens a broad range of analysis techniques, from purely qualitative to purely quantitative methods. A recording that can be played back many times and at various speeds is useful for visual inspection. Even a regular video recording can be used to extract quantitative motion data, as the later chapters show. Video recordings are also commonly used as a reference with sensor-based motion-tracking technologies, where the video helps interpret the numerical results qualitatively.

## What is a video file?

Find a video file on the computer, for example the file *dancer.avi* in the toolbox's `examples` folder (its full path is in `mg.examples.dance`). On most systems (Linux, Mac, Windows), selecting something like "properties" in the file inspector shows basic information about the video content.

- What are the dimensions?
- What is the framerate?
- What type of compression is used?

A digital video file can be seen as a series of still images, which allows various mathematical operations to be done on the file.

This is a typical file dialogue with information about a file:

![Video file information](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/video_info_320.png)

The dialogue shows the dimensions (640 pixels wide, 480 pixels tall) and framerate (30 frames per second).

## Compression

The properties in the dialogue show that the video stream is compressed with the H.264 standard, the most common video compression codec. It is a *lossy codec*, meaning it throws away lots of data when compressing the file. H.264 is also a *time-based* compression codec, which compares frames over time and only stores the information that changes between so-called keyframes. This is an efficient way of creating good-looking videos, but it is less suited to analysis.

For analysis, Motion JPEG (MJPEG) is often preferable. It stores a complete image for each frame, which leads to larger video files but faster and easier processing.

MGT relies on the fast and versatile [FFmpeg](https://ffmpeg.org/), which handles almost any video encoder or container. Some functions that rely more on computer vision techniques, or render text-based analysis from a video, use [OpenCV](https://github.com/opencv/opencv). OpenCV works best with MJPEG encoding and .AVI containers, so these functions convert videos to this format automatically.

## Video as a stream of numbers

A video file is a series of matrices with numbers:

![A video file is just a collection of numbers](https://raw.githubusercontent.com/fourMs/MGT-python/master/docs/images/digital-video.png)

Each pixel is stored in a standard video file as a number between 0 and 255 in each plane. A greyscale image needs only one plane, where 0 means black and 255 means white. A colour image has three planes, one each for red, green and blue, and four when an alpha (transparency) plane is added, as in the figure.


## The frame rate is a number in the file, not a fact about time

The frame rate in the file properties is easily read as a measurement, but it is a number the
container declares. Everything MGT reports about *when* something happened is that number
multiplied or divided by something: a time axis in seconds, a motion tempo in beats per minute, a
filter band in hertz, a speed in pixels per second. If the rate is wrong, nothing fails. The answer
is rescaled by the ratio of the two rates and still looks like a measurement.

Consider a 29.97 frames-per-second clip whose motion has a true periodicity of 2.00 Hz. With the
rate taken from the file, the code gives 2.00 Hz, 120 beats a minute. Told the clip is 25 frames a
second, the same code returns 100 beats a minute. Told 20, it returns 80, and told 15, it returns 60.
None of these gives an error message, and any of them could be a dancer's step rate.

When a function asks for a frame rate, pass the one from the file, `mv.fps` or the `fps` field the
pose extractor returns, not a number typed into the script. Where a rate has to be written
down—in a filename, a notebook, a methods section—note where it came from too.

A second problem is quieter. A file's header describes the file but does not guarantee the
contents. A clip encoded at 25 frames a second from a source that only changed 5 times a second
declares 25, contains the right number of frames for 25, and lasts exactly as long as 25 implies.
Four fifths of its frames are repeats of the one before. Every check based on the header agrees
with itself. Only decoding the frames and comparing them reveals the repeats, and that is cheap
enough to do when a recording chain is unfamiliar. Repeated frames matter most for anything that
measures change between frames, which is most of what the toolbox does, since they read as
stillness that was never there.

MGT's own handling of the rate, including which functions accept one, is set out under
[the frame rate](https://fourms.github.io/MGT-python/user-guide/loading/#the-frame-rate-and-what-it-costs-to-be-wrong-about-it)
in the documentation.

## Recording video for analysis

A video recording meant for analysis is quite different from one shot for documentary or artistic purposes. The latter usually aims at an aesthetically pleasing result, which often includes continuous variation in the shots through changes in the lighting, background, zooming, panning, etc. A recording for analysis is the opposite. It is best made in a controlled studio or lab setting with as few camera changes as possible. This keeps the *content* of the recording, the human motion, in focus, and not the motion of the camera or the environment (Jensenius, 2018).

A controlled environment may be the best choice from a purely scientific point of view, but useful recordings can also be made in the field. This requires some planning and attention to detail:

-   Foreground/background: Place the participant in front of a background that is as plain as possible so that the important and unimportant elements in the image are easy to tell apart. Avoid backgrounds with moving objects since these may influence the analysis.

-   Lighting: Avoid changing lights, as they will influence the final video. It may be worth recording with an infrared camera in dark locations or if the lights change rapidly (such as in a disco or club concert). Some consumer cameras have a "night mode" that serves the same purpose. Even though such recordings' visual results may be unsatisfactory, they can still work well for computer-based motion analysis.

-   Camera placement: Place the camera on a tripod, and avoid moving the camera while recording. Panning and zooming make it more challenging to analyse the content of the recordings later. If both overview images and close-ups are needed, use two or more cameras to capture different parts of the scene.

-   Image quality: Record at the highest spatial (number of pixels), temporal (frames per second), and compression (format and ratio) settings the camera allows. In practice, image quality has to be balanced against file size and processing time.

## See also

- [Core Classes](https://fourms.github.io/MGT-python/user-guide/core-classes/) on the documentation site: the classes and their methods

## References

- Jensenius, A. R. (2018). Methods for studying music-related body motion. In R. Bader (Ed.), *Springer handbook of systematic musicology* (pp. 805–818). Springer Berlin Heidelberg. https://doi.org/10.1007/978-3-662-55004-5_38
