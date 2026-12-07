# encriox's logo

An ox on a globe: `encriox-artwork.jpg` is the artwork as the user gave it, 2026-12-07, and `encriox.svg` the logo
traced from it, the one every other form is made from: the site's (`site/`) and the app's icons and logo, which
`scripts/branding` writes into a checkout as Fenix's vector drawables (patch 0029). `encriox-wordmark.svg` is the name
beside it in the app, set in DejaVu Sans Bold and traced, so that the app's does not hang on the fonts installed.

**All three are licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)**, by SystemHalted, unlike
the rest of this repository, which is MPL-2.0 (W2, W36). The licence grants no right to the name or to the logo as a
mark: a browser built from encriox's source under another name does not carry them (`AGENTS.md`, hard constraint 3).

`encriox.svg` was traced with potrace 1.16 from a square around the globe, its ink `#32312C`, the artwork's, on no
background; the artwork's paper is `#FCF8F0`:

```sh
magick encriox-artwork.jpg -crop 1043x1043+859+246 +repage -colorspace gray -threshold 50% crop.pbm
potrace crop.pbm -s --flat -t 25 -O 0.4 -r 72 -o traced.svg
magick -background white -fill black -font DejaVu-Sans-Bold -pointsize 600 label:encriox -trim +repage word.png
magick word.png -threshold 50% word.pbm
potrace word.pbm -s --flat -t 10 -O 0.4 -r 72 -o traced-word.svg
```
