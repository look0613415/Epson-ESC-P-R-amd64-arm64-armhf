#!/bin/sh
# escpr-merged 卸载器：按安装时写下的清单逐个删除，不碰 dpkg 管理的文件
set -u
MANIFEST="/usr/local/etc/escpr-merged.manifest"
LOG_PREFIX="[escpr-merged]"
say() { printf '%s %s\n' "$LOG_PREFIX" "$*"; }

[ "$(id -u)" = "0" ] || { echo "需要 root：sudo ./uninstall.sh" >&2; exit 1; }
[ -f "$MANIFEST" ] || { echo "没有找到安装清单 $MANIFEST，可能没装过" >&2; exit 1; }

printf '%s 确认卸载 escpr-merged？[y/N] ' "$LOG_PREFIX"
read -r a || a=n
case "$a" in y|Y|yes|YES) ;; *) say "已取消"; exit 0 ;; esac

while IFS= read -r f; do
  [ -n "$f" ] || continue
  [ -L "$f" ] && { rm -f "$f"; say "  - $f (链接)"; continue; }
  case "$f" in
    *epson-inkjet-printer-escpr*) [ -d "$f" ] && { rm -rf "$f"; say "  - $f/"; continue; } ;;
  esac
  [ -f "$f" ] && { rm -f "$f"; say "  - $f"; }
done < "$MANIFEST"

for d in /usr/lib/printer-driver-escpr /usr/local/etc; do
  [ -d "$d" ] && rmdir "$d" 2>/dev/null
done
rm -f /etc/ld.so.conf.d/escpr-merged.conf
command -v ldconfig >/dev/null 2>&1 && ldconfig
rm -f "$MANIFEST"

if command -v systemctl >/dev/null 2>&1; then systemctl restart cups 2>/dev/null || true
elif command -v service >/dev/null 2>&1; then service cups restart 2>/dev/null || true
fi
say "卸载完成（已装好的打印机队列保留，驱动文件已移除）"
