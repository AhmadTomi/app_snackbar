# Changelog

## 0.0.2

* Fix snackbars that never auto-dismissed after a burst of notifications while
  the mouse moved over the stack: hover pause/resume is now owned by a
  per-item state, so it always resumes the same item it paused, including when
  the list slot is reused for another item or unmounted while hovered.
* Give each snackbar card a stable key.
* Snackbars with a non-positive duration (persistent) no longer dismiss after
  a hover.

## 0.0.1

* Initial release of `app_snackbar`.
* Multi-stacking support for Desktop and Web (`Alignment.bottomRight`).
* Responsive single-toast adaptation for Mobile (`Alignment.topCenter`).
* Pause on hover auto-dismiss timer support.
* Compatibility with custom zoom and scaling builders via `AppSnackbarScope` & `AppSnackbar.init()`.
* Context-less static access and `BuildContext` extensions.
* Custom visual styling via `AppSnackbarTheme`.
