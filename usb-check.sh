#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "用法: $0 [持续秒数(1-300，默认30)]" >&2
}

duration="${1:-30}"
if [[ $# -gt 1 ]] || [[ ! "$duration" =~ ^[1-9][0-9]{0,2}$ ]] || (( duration < 1 || duration > 300 )); then
  echo "错误: 持续秒数必须为 1 到 300 之间的整数。" >&2
  usage
  exit 1
fi

umask 077
tmp_dir="$(mktemp -d "${TMPDIR:-/tmp}/usb-check.XXXXXX")"
trap 'rm -rf "$tmp_dir"' EXIT

prev_file="$tmp_dir/prev.txt"
curr_file="$tmp_dir/curr.txt"

snapshot() { ioreg -p IOUSB -w 0 | sed -E "s/, registered,.*/>/"; }
snapshot > "$prev_file"
cat "$prev_file"
echo "[$(date '+%H:%M:%S')] 开始监听 IOUSB 设备树变化（共 ${duration} 秒，每秒采样一次）..."

for (( i = 1; i <= duration; i++ )); do
  sleep 1
  snapshot > "$curr_file"
  if ! cmp -s "$prev_file" "$curr_file"; then
    echo "[$(date '+%H:%M:%S')] 检测到 USB 设备树变化（第 ${i} 秒）："
    diff -u "$prev_file" "$curr_file" || true
    mv "$curr_file" "$prev_file"
  fi
done

echo "[$(date '+%H:%M:%S')] 监听结束，未再继续采样。"
