# AviTab (bundled with this aircraft)

This folder is **AviTab 1.2.0**, unmodified, as released by TeamAvitab. It is bundled with the aircraft so that the
cockpit tablets work without a separate install.

- Project and source code: https://github.com/TeamAvitab/avitab
- This release and its source: https://github.com/TeamAvitab/avitab/releases/tag/v1.2.0
  (source at tag `v1.2.0`: https://github.com/TeamAvitab/avitab/tree/v1.2.0)
- Release package used: `Avitab-1.2.0.zip`,
  SHA-256 `266b0751fa6c789a7159db3d34c73b0074b954306dc983572d11186e4e3ab183`
- License: GNU Affero General Public License v3, full text in `LICENSE` (from the project repository; the release
  package refers to it but does not contain it). Third-party libraries and their licenses: `LICENSING.md`.
- Copyright: Folke Will (original AviTab) and the AviTab contributors / TeamAvitab.

Nothing here is changed by this aircraft project. The aircraft only tells AviTab where to draw (`../../Avitab.json`)
and switches it on and off (`avitab/panel_powered`, `avitab/brightness`, from the tablet keys).

AviTab writes its own files here while it runs (settings, logs, downloaded map tiles, chart service logins). They are
not part of the aircraft and are not kept in its repository.
