For complete documentation see **[Preprocessing](https://fourms.github.io/MGT-python/user-guide/preprocessing/)** on the docs site.

---

All preprocessing is applied at load time via `MgVideo` constructor arguments. Steps execute in this order: trim → skip → fix → rotate → contrast/brightness → crop → grayscale.

```python
import musicalgestures as mg

mv = mg.MgVideo(
    '/path/to/video.avi',
    starttime=5,        # trim start (seconds)
    endtime=15,         # trim end (seconds)
    skip=3,             # keep every 4th frame
    rotate=90,          # degrees
    contrast=100,       # -100 to 100
    brightness=20,      # -100 to 100
    crop='auto',        # 'auto', 'manual', or None
    color=False,        # False = grayscale
)
```

## Key parameters

| Parameter | Description |
|---|---|
| `starttime`, `endtime` | Trim to a time range in seconds |
| `skip` | Skip n frames between each kept frame |
| `frames` | Fix total frame count (−1 for keyframes only) |
| `rotate` | Rotation angle in degrees |
| `contrast`, `brightness` | Percentage adjustment, −100 to 100 |
| `crop` | `'auto'` (motion-based) or `'manual'` (draw rectangle) |
| `color` | `False` for grayscale mode |
| `keep_all` | Keep intermediate files from each step |

## Output files

By default each method appends a suffix: `dance_history.avi`. With `overwrite=True` (default) an existing file is replaced in place; set `overwrite=False` for the old auto-increment behaviour: `dance_history_0.avi`, `dance_history_1.avi`, etc.
