#!/bin/bash
# temp-monitor.sh - Xfce panel CPU temperature for Generic Monitor (genmon)
# Shows the highest core temperature in Celsius.

# ============================================
# CONFIG (edit values here only)
# ============================================
DUMMY_TEMP=50               # Fixed test value in Celsius. Empty = read the real sensor
PAD_LEFT=2                  # Horizontal margin: spaces before the value
PAD_RIGHT=2                 # Horizontal margin: spaces after the value
FONT_FAMILY="monospace"     # Font name
FONT_SIZE="medium"           # xx-small, x-small, small, medium, or a number like 10000 (10 pt)
TEXT_COLOR=""               # Empty = theme color. Example: "#e6ebef"
LABEL_TEMP=""               # Empty = value only. Example: "TEMP:"
NO_TEMP_TEXT="N/A"          # Shown when no sensor is found, e.g. inside a VM (max 3 characters)

# ============================================
# Highest core temperature (millidegrees Celsius)
# ============================================
temp_max=0

if [ -n "$DUMMY_TEMP" ]; then
  # Dummy mode: convert Celsius to millidegrees
  temp_max=$(( DUMMY_TEMP * 1000 ))
else
  for h in /sys/class/hwmon/hwmon*; do
    case "$(cat "$h/name" 2>/dev/null)" in
      coretemp|k10temp|zenpower) ;;
      *) continue ;;
    esac
    for t in "$h"/temp*_input; do
      [ -r "$t" ] || continue
      v=$(cat "$t" 2>/dev/null)
      [ "${v:-0}" -gt "$temp_max" ] && temp_max=$v
    done
  done

  # Fallback: generic thermal zones
  if [ "$temp_max" -le 0 ]; then
    for t in /sys/class/thermal/thermal_zone*/temp; do
      [ -r "$t" ] || continue
      v=$(cat "$t" 2>/dev/null)
      [ "${v:-0}" -gt "$temp_max" ] && temp_max=$v
    done
  fi
fi

if [ "$temp_max" -gt 0 ]; then
  value="$(printf "%3s" "$(( (temp_max + 500) / 1000 ))")°C"
else
  value="$(printf "%3s" "$NO_TEMP_TEXT")  "
fi
[ -n "$LABEL_TEMP" ] && value="$LABEL_TEMP $value"

# ============================================
# Output for genmon (one line)
# ============================================
attrs="font_family='$FONT_FAMILY' size='$FONT_SIZE'"
[ -n "$TEXT_COLOR" ] && attrs="$attrs foreground='$TEXT_COLOR'"

pad_l=$(printf "%${PAD_LEFT}s" "")
pad_r=$(printf "%${PAD_RIGHT}s" "")
echo "<txt><span ${attrs}>${pad_l}${value}${pad_r}</span></txt>"