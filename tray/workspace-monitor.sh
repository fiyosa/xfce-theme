#!/bin/bash
# workspace-monitor.sh - Xfce panel workspace indicator for Generic Monitor (genmon)
# Shows one dot per workspace. The active workspace is a filled, colored dot.

# ============================================
# CONFIG (edit values here only)
# ============================================
PAD_LEFT=2                  # Horizontal margin: spaces before the dots
PAD_RIGHT=0                 # Horizontal margin: spaces after the dots
FONT_FAMILY="monospace"     # Font name
FONT_SIZE="medium"           # xx-small, x-small, small, medium, or a number like 10000 (10 pt)
TEXT_COLOR=""               # Empty = theme color. Example: "#e6ebef"

DOT_ACTIVE="●"              # Symbol for the active workspace
DOT_INACTIVE="○"            # Symbol for the other workspaces
COLOR_ACTIVE="#5294e2"      # Color of the active dot
COLOR_INACTIVE=""           # Empty = same as TEXT_COLOR. Example: "#7a7f8c"
DOT_SPACING=1               # Spaces between dots

# ============================================
# Read workspace info from the window manager (single xprop call)
# ============================================
{ read -r total; read -r current; } < <(xprop -root _NET_NUMBER_OF_DESKTOPS _NET_CURRENT_DESKTOP 2>/dev/null | awk '{print $NF}')
total=${total:-1}
current=${current:-0}

# ============================================
# Build the dots
# ============================================
gap=$(printf "%${DOT_SPACING}s" "")
dots=""
for (( i=0; i<total; i++ )); do
  if [ "$i" -eq "$current" ]; then
    dots+="<span foreground='$COLOR_ACTIVE'>$DOT_ACTIVE</span>"
  elif [ -n "$COLOR_INACTIVE" ]; then
    dots+="<span foreground='$COLOR_INACTIVE'>$DOT_INACTIVE</span>"
  else
    dots+="$DOT_INACTIVE"
  fi
  [ "$i" -lt $(( total - 1 )) ] && dots+="$gap"
done

# ============================================
# Output for genmon (one line)
# ============================================
attrs="font_family='$FONT_FAMILY' size='$FONT_SIZE'"
[ -n "$TEXT_COLOR" ] && attrs="$attrs foreground='$TEXT_COLOR'"

pad_l=$(printf "%${PAD_LEFT}s" "")
pad_r=$(printf "%${PAD_RIGHT}s" "")
echo "<txt><span ${attrs}>${pad_l}${dots}${pad_r}</span></txt>"