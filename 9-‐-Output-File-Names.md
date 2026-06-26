For complete documentation see **[Preprocessing](https://fourms.github.io/MGT-python/user-guide/preprocessing/#output-file-names-and-overwriting)** on the docs site.

---

Every analysis method accepts two parameters that control output file naming:

- **`target_name`** — the output file path. If `None` (default), a suffix is appended to the source filename in the same directory. For example, `history` on `dance.avi` gives `dance_history.avi`.

- **`overwrite`** — if `False` (default), an existing file is never replaced; instead the name is silently incremented: `dance_history.avi` → `dance_history_0.avi` → `dance_history_1.avi`. Set `overwrite=True` to always replace the existing file.

```python
import musicalgestures as mg

mv = mg.MgVideo('/path/to/video.avi')
mv.history(target_name='/output/my_history.avi', overwrite=True)
```
