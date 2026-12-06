Every analysis writes files, and after an afternoon of work a folder can hold dozens.
Two parameters, accepted by every analysis method, decide what each file is called and
whether a re-run replaces the old file or sits beside it:

- `target_name`: the output file path. If `None` (default), a suffix is appended to the source filename in the same directory. For example, `history` on `dance.avi` gives `dance_history.avi`.

- `overwrite`: if `True` (default), an existing file is replaced in place, so re-running a method overwrites the previous result. With `overwrite=False`, the name is silently incremented and every run is kept: `dance_history.avi` → `dance_history_0.avi` → `dance_history_1.avi`.

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')
mv.history(target_name='/output/my_history.avi', overwrite=False)   # keep every run
```

Prerequisites: [04 Video-based Processes](04-‐-Video‐based-Processes).

## Reference

- [Output file names and overwriting](https://fourms.github.io/MGT-python/user-guide/preprocessing/#output-file-names-and-overwriting) on the documentation site
