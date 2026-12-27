# Bookish listing and artwork

[English listing](listing-en-US.md) · [Asset notes](asset-notes.md)

From the repository root, run `./store/google_play/prepare.sh` with ImageMagick 7 to rebuild and validate the images.

- `assets/app-icon-512.png`, 512 × 512 and under 1 MB
- `assets/feature-graphic-1024x500.png`, 1024 × 500 and under 15 MB
- four portrait screenshots in `assets/phone`, each 1080 × 1920 and under 8 MB

After a UI change, regenerate the source screenshots before rebuilding the images.

```sh
./tool/generate_readme_screenshots.sh
./store/google_play/prepare.sh
```
