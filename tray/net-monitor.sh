#!/bin/bash
# net-monitor.sh - Xfce panel network speed for Generic Monitor (genmon)
# No sleep: compares byte counters with the previous run, so Period can be 1 second.
# The first run after boot shows 0.00 because there is no previous sample yet.

# ============================================
# CONFIG (edit values here only)
# ============================================
PAD_LEFT=2                  # Horizontal margin: spaces before each line
PAD_RIGHT=2                 # Horizontal margin: spaces after each line
FONT_FAMILY="monospace"     # Font name, keep monospace so columns stay aligned
FONT_SIZE="medium"           # xx-small, x-small, small, medium, or a number like 10000 (10 pt)
TEXT_COLOR=""               # Empty = theme color. Example: "#e6ebef"

PING_TARGET="1.1.1.1"       # Only used to detect the active network interface
ARROW_UP="↑"
ARROW_DOWN="↓"
NET_WIDTH=12                # Width of the speed column (longest value: "1023.99 KB/s")
STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/net-monitor.state"

# ============================================
# Current counters
# ============================================
iface=$(ip route get "$PING_TARGET" 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev") {print $(i+1); exit}}')
iface=${iface:-lo}
rx=$(cat "/sys/class/net/$iface/statistics/rx_bytes" 2>/dev/null || echo 0)
tx=$(cat "/sys/class/net/$iface/statistics/tx_bytes" 2>/dev/null || echo 0)
now=$(date +%s.%N)

# ============================================
# Previous counters (saved by the last run)
# ============================================
p_iface=""; p_rx=0; p_tx=0; p_time=0
[ -r "$STATE_FILE" ] && read -r p_iface p_rx p_tx p_time < "$STATE_FILE"
echo "$iface $rx $tx $now" > "$STATE_FILE"

# ============================================
# Speed in bytes per second
# ============================================
speed() {
  awk -v a="$1" -v b="$2" -v t1="$now" -v t0="$p_time" -v same="$3" 'BEGIN{
    d = t1 - t0
    if (same != 1 || d <= 0.05 || a < b) print 0; else printf "%d", (a - b) / d
  }'
}
same=0; [ "$p_iface" = "$iface" ] && same=1
up_bps=$(speed "$tx" "$p_tx" "$same")
down_bps=$(speed "$rx" "$p_rx" "$same")

fmt() { awk -v b="$1" 'BEGIN{ if (b>=1048576) printf "%.2f MB/s", b/1048576; else printf "%.2f KB/s", b/1024 }'; }
up=$(fmt "$up_bps")
down=$(fmt "$down_bps")

# ============================================
# Output for genmon (two lines)
# ============================================
attrs="font_family='$FONT_FAMILY' size='$FONT_SIZE'"
[ -n "$TEXT_COLOR" ] && attrs="$attrs foreground='$TEXT_COLOR'"

pad_l=$(printf "%${PAD_LEFT}s" "")
pad_r=$(printf "%${PAD_RIGHT}s" "")

l1=$(printf "%s %${NET_WIDTH}s" "$ARROW_UP" "$up")
l2=$(printf "%s %${NET_WIDTH}s" "$ARROW_DOWN" "$down")
echo "<txt><span ${attrs}>${pad_l}${l1}${pad_r}"$'\n'"${pad_l}${l2}${pad_r}</span></txt>"