#!/bin/bash

# TODO: How to close record if launched from Rofi??
# Open some kind of floating window (so it doens't move anything)
# so the process can be closed

# Usage: record.sh [--screen]
#   default:   draw an area to record
#   --screen:  click a display to record the full screen
slurp_args=()
case "$1" in
  "") ;;
  --screen) slurp_args=(-o -r) ;;
  *) echo "Usage: $0 [--screen]" >&2; exit 1 ;;
esac

geometry=$(slurp "${slurp_args[@]}") || exit 1

name=$(xdg-user-dir VIDEOS)/$(date +'Recording_%s.mp4')

# Keep proper colors
# https://trac.ffmpeg.org/wiki/Capture/Desktop#LosslessRecording
# Looks like Slack doesn't like the rgb colors (everything is pink)
# Needs high10 or such h264 profile for 10bit colors
# high10 doesn't support lossless
# -c libx264rgb -p crf=0 -p preset=ultrafast -p color_range=2 -p format=gbrp \
# Windows (Media Foundation), browsers and most hw decoders only handle
# 8-bit 4:2:0 H.264 High profile. crf=0 (lossless) forces High 4:4:4
# Predictive, and -p pix_fmt is ignored by wf-recorder (use -x).
# 4:2:0 halves chroma resolution, blurring thin coloured lines, so upscale 2x
# (nearest neighbour) first: chroma then stays at full original resolution.
# Only when the result fits 4096x2304 (hw decoder / level 5.1 limit), so big
# regions like full 4K screens are recorded at native size (plain 4:2:0).
# Crop to even dimensions for yuv420p. 30fps keeps the frames at level 5.1.
# color_range=tv: otherwise output is full-range yuvj420p.
# Convert with BT.709 matrix explicitly and tag the file so players don't
# guess (untagged HD video is assumed 709, conversion default is 601).
# -p pix_fmt=yuv422p10le -p crf=0 -p preset=ultrafast -p profile=high444 \
UPSCALE='lte(iw,2048)*lte(ih,1152)'
wf-recorder \
  -r 30 -x yuv420p -p crf=18 -p preset=veryfast -p profile=high \
  -p color_range=tv -p colorspace=bt709 -p color_primaries=bt709 -p color_trc=bt709 \
  -F "crop=trunc(iw/2)*2:trunc(ih/2)*2,scale=w='if($UPSCALE,iw*2,iw)':h='if($UPSCALE,ih*2,ih)':flags=neighbor:out_color_matrix=bt709:out_range=tv,format=yuv420p" \
  -g "$geometry" -f "$name"

echo "$name"
