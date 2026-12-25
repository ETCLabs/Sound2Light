#!/bin/sh
# Creates all icon and logo files from the SVG files in this folder.
# Needs macOS (iconutil), rsvg-convert (brew install librsvg) and magick (brew install imagemagick).
set -e
cd "$(dirname "$0")"
T=$(mktemp -d)

# macOS icon, the sizes up to 32 pixels use the simpler drawing:
mkdir "$T/s.iconset"
for s in 16 32 128 256 512; do
	for scale in 1 2; do
		px=$((s * scale)); src=icon.svg; suffix=""
		[ $px -le 32 ] && src=icon-small.svg
		[ $scale = 2 ] && suffix="@2x"
		rsvg-convert -w $px "$src" -o "$T/s.iconset/icon_${s}x${s}$suffix.png"
	done
done
iconutil -c icns "$T/s.iconset" -o sound2light.icns

# Windows icon, without the margin that macOS icons have:
for s in 16 24 32 48 64 128 256; do
	if [ $s -le 32 ]; then src=icon-small.svg; box="64 64 896 896"; else src=icon.svg; box="100 100 824 824"; fi
	sed "s/viewBox=\"0 0 1024 1024\"/viewBox=\"$box\"/" "$src" | rsvg-convert -w $s -o "$T/$(printf %03d $s).png"
done
magick "$T"/[0-9]*.png sound2light.ico

# About window (shown at 200 x 200) and splash screen (shown at 480 x 180):
rsvg-convert -w 400 icon.svg -o icon.png
rsvg-convert -w 800 logo-dark.svg -o "$T/logo.png"
magick -size 960x360 xc:'#1b2740' "$T/logo.png" -gravity center -composite -strip splash.png

rm -r "$T"
