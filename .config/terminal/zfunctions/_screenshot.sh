#compdef screenshot.sh

_arguments \
  '(--active-window --ask)--select[draw an area (default: focused output)]' \
  '(--select --ask)--active-window[capture the focused window]' \
  '(-s --save --ask)'{-s,--save}'[save to ~/Pictures/Screenshots instead of the clipboard]' \
  '(-w --wait --ask)'{-w,--wait}'[wait before capturing]:seconds' \
  '(- *)--ask[choose options in a dialog]'
