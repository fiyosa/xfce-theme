#!/bin/bash
# system-monitor.sh - Xfce panel CPU, MEM, GPU, and SWP for Generic Monitor (genmon)

# ============================================
# CONFIG (edit values here only)
# ============================================
PAD_LEFT=0                 # Horizontal margin: spaces before each line
PAD_RIGHT=0                 # Horizontal margin: spaces after each line
FONT_FAMILY="monospace"     # Font name, keep monospace so columns stay aligned
FONT_SIZE="medium"           # xx-small, x-small, small, medium, or a number like 10000 (10 pt)
TEXT_COLOR=""               # Empty = theme color. Example: "#e6ebef"

SAMPLE_SECONDS=1            # Measurement window in whole seconds (Period must be larger)

LABEL_CPU="CPU:"
LABEL_MEM="MEM:"
LABEL_GPU="GPU:"
LABEL_SWP="SWP:"

GPU_WIDTH=4                 # Width of the GPU value column
NO_GPU_TEXT="0%"            # Shown when no supported GPU is found (e.g. inside a VM)

# ============================================
# Detect GPU source by vendor
# ============================================
gpu_src=none
for d in /sys/class/drm/card*/device; do
  [ -r "$d/vendor" ] || continue
  if [ -r "$d/gpu_busy_percent" ]; then gpu_src=amd; amdfile="$d/gpu_busy_percent"; break; fi
  if [ "$(cat "$d/vendor")" = "0x8086" ] && command -v intel_gpu_top >/dev/null; then gpu_src=intel; fi
done
if [ "$gpu_src" = none ] && command -v nvidia-smi >/dev/null && nvidia-smi >/dev/null 2>&1; then gpu_src=nvidia; fi

# Intel GPU sampling runs in the background during the measurement window
gpufile=$(mktemp)
if [ "$gpu_src" = intel ]; then
  timeout -s INT $((SAMPLE_SECONDS + 1)) intel_gpu_top -J -s $((SAMPLE_SECONDS * 1000)) > "$gpufile" 2>/dev/null &
fi

# ============================================
# Sampling
# ============================================
read -r _ u1 n1 s1 i1 w1 q1 sq1 _ < /proc/stat
sleep "$SAMPLE_SECONDS"
read -r _ u2 n2 s2 i2 w2 q2 sq2 _ < /proc/stat
wait

# CPU usage
idle=$(( (i2 + w2) - (i1 + w1) ))
total=$(( (u2+n2+s2+i2+w2+q2+sq2) - (u1+n1+s1+i1+w1+q1+sq1) ))
[ "$total" -gt 0 ] && cpu=$(( 100 * (total - idle) / total )) || cpu=0

# Memory and swap usage
ram=$(free | awk '/Mem:/ {printf "%.0f", ($2-$7)/$2*100}')
swp=$(free | awk '/Swap:/ {if ($2>0) printf "%.0f", $3/$2*100; else print 0}')

# GPU usage
case $gpu_src in
  amd)    gpu=$(cat "$amdfile") ;;
  intel)  gpu=$(grep -A3 '"Render/3D' "$gpufile" | grep -o '"busy": *[0-9.]*' | tail -1 | grep -o '[0-9.]*$') ;;
  nvidia) gpu=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits | head -1) ;;
esac
if [ "$gpu_src" = none ]; then gpu_txt="$NO_GPU_TEXT"; else gpu_txt="$(printf "%.0f" "${gpu:-0}")%"; fi
rm -f "$gpufile"

# ============================================
# Output for genmon (two lines)
# ============================================
attrs="font_family='$FONT_FAMILY' size='$FONT_SIZE'"
[ -n "$TEXT_COLOR" ] && attrs="$attrs foreground='$TEXT_COLOR'"

pad_l=$(printf "%${PAD_LEFT}s" "")
pad_r=$(printf "%${PAD_RIGHT}s" "")

l1=$(printf "%s %3s%%  %s %3s%%" "$LABEL_CPU" "$cpu" "$LABEL_MEM" "$ram")
l2=$(printf "%s %${GPU_WIDTH}s  %s %3s%%" "$LABEL_GPU" "$gpu_txt" "$LABEL_SWP" "$swp")
echo "<txt><span ${attrs}>${pad_l}${l1}${pad_r}"$'\n'"${pad_l}${l2}${pad_r}</span></txt>"