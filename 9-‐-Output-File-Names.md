For complete documentation see **[Preprocessing](https://fourms.github.io/MGT-python/user-guide/preprocessing/#output-file-names-and-overwriting)** on the docs site.

---

Every analysis method accepts two parameters that control output file naming:

- **`target_name`** — the output file path. If `None` (default), a suffix is appended to the source filename in the same directory. For example, `history` on `dance.avi` gives `dance_history.avi`.

- **`overwrite`** — if `True` (default), an existing file is replaced in place, so re-running a method overwrites the previous result. Set `overwrite=False` for the old behaviour, where the name is silently incremented instead: `dance_history.avi` → `dance_history_0.avi` → `dance_history_1.avi`.

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')
mv.history(target_name='/output/my_history.avi', overwrite=False)   # keep every run
```
