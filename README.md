# Nuke Thumbnail Orientation Repro

Minimal Swift package that reproduces the local-file EXIF orientation issue in
`Nuke` when using `ImageRequest.ThumbnailOptions`.

The repro flow matches the app flow:

- pick a photo with `PhotosPicker`
- copy the original bytes as-is into a temp file
- read EXIF orientation metadata
- render the same copied local file twice with `Nuke`
  - `createThumbnailWithTransform = true`
  - `createThumbnailWithTransform = false`

Observed problem:

- for metadata-oriented images, `createThumbnailWithTransform = true` can render
  the image with an incorrect rotation
- `createThumbnailWithTransform = false` works as a workaround while still using
  thumbnail generation

Upstream issue:

- [kean/Nuke#870](https://github.com/kean/Nuke/issues/870)

Suggested repro image:

- a default iOS Simulator Photos image with red flowers
- EXIF orientation `3` is a good candidate

Preview showing the issue:

![Preview showing the orientation problem](Assets/thumbnail-orientation-preview.png)

Open the package in Xcode and use the preview for
`NukeThumbnailOrientationReproScreen`.
