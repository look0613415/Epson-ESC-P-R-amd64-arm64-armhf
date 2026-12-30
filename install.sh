#!/bin/sh
# =====================================================================
#  Epson ESC/P-R 打印驱动 合并安装器  v1.4.4  (多架构)
#  架构: x86_64(amd64) / aarch64(arm64) / armv7l(armhf)
#  一代 escpr 双版本（本包同时内置，按 glibc 自动选）:
#     1.8.10 : 622 个 PPD，需 glibc >= 2.38（Debian 13 / Ubuntu 24.04+）
#     1.7.8  : 568 个 PPD，只需 glibc >= 2.17（老 Armbian / Debian 11/12 兜底）
#     均受 GPL-2.0+ 保护，来源 Debian / 爱普生官方源码包
#  强制切换: --v1-new（用 1.8.10）/ --v1-old（用 1.7.8）
#  二代 escpr2       : 本包不再内置。其目标代码适用爱普生 EULA，禁止第三方
#                      再分发；需用户自行下载官方 deb，用 --v2-src / --v2-deb 装入。
#  修掉的兼容坑: filter 未进 ServerBin、二代库缺 ldconfig、软链丢失、glibc 门槛、
#                Debian t64 命名、apt 包冲突、CUPS 各种启动方式、架构错配
# =====================================================================
set -u

VER="1.4.4"
SRC_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PAYLOAD="$SRC_DIR/files"

OPT_FORCE=0
OPT_SKIP_V2=0
OPT_DRYRUN=0
OPT_MODELS=""
OPT_YES=0
OPT_V2SRC=""
OPT_V2DEB=""
OPT_V1NEW=0
OPT_V1OLD=0

MANIFEST="/usr/local/etc/escpr-merged.manifest"
LD_CONF="/etc/ld.so.conf.d/escpr-merged.conf"
LOG_PREFIX="[escpr-merged]"

say()  { printf '%s %s\n' "$LOG_PREFIX" "$*"; }
warn() { printf '%s WARN: %s\n' "$LOG_PREFIX" "$*" >&2; }
die()  { printf '%s ERROR: %s\n' "$LOG_PREFIX" "$*" >&2; exit 1; }

usage() {
  cat <<EOF
用法: sudo ./install.sh [选项]

  --models "L805 L14150"   只安装型号名匹配的 PPD（省空间，默认全装）
  --v1-new                 强制用一代 1.8.10（622 PPD，需 glibc >= 2.38）
  --v1-old                 强制用一代 1.7.8 （568 PPD，glibc >= 2.17 即可）
  --skip-v2 / --v1-only    只装一代 escpr
  --v2-src DIR             二代从指定目录取（官方 deb 解包后的目录）
  --v2-deb FILE            二代直接从官方 .deb 装入（脚本自己解包到临时目录）
  --force                  忽略 apt 包冲突与 glibc 不满足（不推荐）
  --dry-run                只打印将要做什么，不改动系统
  -y, --yes                不询问，直接执行
  -h, --help               显示本帮助

一代驱动本包同时内置两个版本，默认按 glibc 自动选：
  glibc >= 2.38（Debian 13 / Ubuntu 24.04+） → escpr 1.8.10，622 个 PPD
  glibc <  2.38（Debian 11/12、Armbian bookworm 等）→ escpr 1.7.8，568 个 PPD
两版型号表各自内嵌，PPD 与二进制同版配对安装，不会混装。
二代驱动（escpr2）**不再随包分发**：爱普生 EULA 禁止第三方再分发其目标代码。
需要二代请自备官方安装包（L14150 / L8050 / L18050 等新机）：

  下载：https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX
  安装：sudo ./install.sh --v2-deb epson-inkjet-printer-escpr2_<ver>_<arch>.deb
    或：dpkg-deb -x epson-inkjet-printer-escpr2_<ver>_<arch>.deb /tmp/v2deb
        sudo ./install.sh --v2-src /tmp/v2deb

  安装器会在 /opt、/usr/lib、/usr/local/lib 三条常见路径里自己找 filter 和库，
  并做 ELF 架构校验（amd64 / arm64 / armhf 各自比对 e_machine）。
  许可说明见 LICENSES/Epson-escpr2-license-notice.md 与 THIRD-PARTY-NOTICES.md。

装完: lpinfo -m | grep -i epson   →  然后 lpadmin 添加打印机
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --models)  [ $# -ge 2 ] || die "--models 缺少参数"; OPT_MODELS="${2:-}"; shift 2 ;;
    --v1-new)  OPT_V1NEW=1; OPT_V1OLD=0; shift ;;
    --v1-old)  OPT_V1OLD=1; OPT_V1NEW=0; shift ;;
    --skip-v2|--v1-only) OPT_SKIP_V2=1; shift ;;
    --v2-src)  [ $# -ge 2 ] || die "--v2-src 缺少参数"; OPT_V2SRC="${2:-}"; shift 2 ;;
    --v2-deb)  [ $# -ge 2 ] || die "--v2-deb 缺少参数"; OPT_V2DEB="${2:-}"; shift 2 ;;
    --force)   OPT_FORCE=1; shift ;;
    --dry-run) OPT_DRYRUN=1; shift ;;
    -y|--yes)  OPT_YES=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "未知参数: $1（用 --help 看用法）" ;;
  esac
done

[ "$(id -u)" = "0" ] || die "需要 root 权限，请用 sudo ./install.sh"
[ -d "$PAYLOAD" ] || die "找不到 payload 目录 $PAYLOAD（请在解压后的目录里运行）"

# --v2-deb：官方 deb → 临时目录，再走 --v2-src 的路
if [ -n "$OPT_V2DEB" ]; then
  [ -f "$OPT_V2DEB" ] || die "--v2-deb 文件不存在: $OPT_V2DEB"
  command -v dpkg-deb >/dev/null 2>&1 || die "需要 dpkg-deb（apt install dpkg）才能解 --v2-deb"
  V2_TMP=$(mktemp -d /tmp/v2deb.XXXXXX) || die "无法创建临时目录"
  dpkg-deb -x "$OPT_V2DEB" "$V2_TMP" || die "解包失败: $OPT_V2DEB"
  OPT_V2SRC="$V2_TMP"
  say "已解包二代 deb → $V2_TMP"
fi

# ---------- 1. 架构 ----------
RAW_ARCH=$(uname -m)
case "$RAW_ARCH" in
  aarch64|arm64)          ARCH=arm64; ELF_MACH=183; V2_GLIBC=2.34 ;;
  x86_64|amd64|x64)       ARCH=amd64; ELF_MACH=62;  V2_GLIBC=2.7  ;;
  armv7l|armv7|armhf)     ARCH=armhf; ELF_MACH=40;  V2_GLIBC=2.7  ;;
  armv6l) die "armv6 不受支持（二进制约为 armv7 编译）" ;;
  *) die "不支持的架构 $RAW_ARCH（本包只含 amd64 / arm64 / armhf）" ;;
esac
PLAT="$PAYLOAD/$ARCH"
[ -d "$PLAT/filter" ] || die "缺少 $PLAT/filter（包不完整，先重新解压）"
say "架构 $RAW_ARCH → $ARCH"

# ---------- 2. glibc ----------
GLIBC=$( (ldd --version 2>/dev/null || echo "") | head -1 | grep -oE '[0-9]+\.[0-9]+$' )
[ -n "${GLIBC:-}" ] || GLIBC="0.0"
glibc_ge() {
  if command -v dpkg >/dev/null 2>&1; then
    dpkg --compare-versions "$GLIBC" ge "$1" && return 0 || return 1
  fi
  awk -v have="$GLIBC" -v need="$1" 'BEGIN{
    split(have,a,"."); split(need,b,".");
    if (a[1]+0 > b[1]+0) exit 0;
    if (a[1]+0 < b[1]+0) exit 1;
    exit (a[2]+0 >= b[2]+0) ? 0 : 1;
  }'
}
say "glibc $GLIBC"

# ---------- 2b. 一代版本选择（1.8.10 / 1.7.8 双轨） ----------
V1_GLIBC_NEW="2.38"
V1_NEW=0
if [ -d "$PLAT/v10810/filter" ] && [ -f "$PLAT/v10810/lib/libescpr.so.1.0.0" ]; then
  if   [ "$OPT_V1OLD" = "1" ]; then
    say "一代：按 --v1-old 强制用 1.7.8"
  elif [ "$OPT_V1NEW" = "1" ]; then
    if glibc_ge "$V1_GLIBC_NEW"; then
      V1_NEW=1; say "一代：按 --v1-new 用 1.8.10"
    elif [ "$OPT_FORCE" = "1" ]; then
      V1_NEW=1; warn "glibc $GLIBC < $V1_GLIBC_NEW，1.8.10 可能跑不起来（--force 强行继续）"
    else
      warn "glibc $GLIBC < $V1_GLIBC_NEW，1.8.10 跑不起来 → 回落到 1.7.8"
    fi
  elif glibc_ge "$V1_GLIBC_NEW"; then
    V1_NEW=1; say "一代：glibc $GLIBC >= $V1_GLIBC_NEW → 自动选 1.8.10"
  else
    say "一代：glibc $GLIBC < $V1_GLIBC_NEW → 自动选 1.7.8（兼容老系统）"
  fi
else
  warn "包内没有 1.8.10 资源（files/$ARCH/v10810），只能装 1.7.8"
fi
SRC1="$PLAT"
PPD1="$PAYLOAD/common/ppd/escpr"
V1_LABEL="1.7.8"
if [ "$V1_NEW" = "1" ]; then
  SRC1="$PLAT/v10810"; PPD1="$PAYLOAD/common/ppd/escpr-1.8.10"; V1_LABEL="1.8.10"
fi
[ -d "$SRC1/filter" ] || die "缺少 $SRC1/filter（包不完整，先重新解压）"
[ -d "$PPD1" ] || die "缺少一代 PPD 目录 $PPD1（包不完整）"
V1_PPD_N=$(ls -1 "$PPD1" 2>/dev/null | grep -ciE '\.ppd(\.gz)?$')
say "一代 escpr $V1_LABEL：$V1_PPD_N 个 PPD"

# ---------- 3. 二代来源 ----------
V2_FILT=""     # 含 epson-escpr2 的目录
V2_LIB=""      # libescpr2.so.1.0.0（可能没有，静态链接时不需要）
V2_PPD=""      # 二代 PPD 目录
if [ "$OPT_SKIP_V2" = "0" ]; then
  if [ -n "$OPT_V2SRC" ]; then
    [ -d "$OPT_V2SRC" ] || die "--v2-src 目录不存在: $OPT_V2SRC"
    for c in "$OPT_V2SRC"/opt/epson-inkjet-printer-escpr2/cups/lib/filter \
             "$OPT_V2SRC"/opt/epson-inkjet-printer-escpr2/lib/cups/filter \
             "$OPT_V2SRC"/opt/epson-inkjet-printer-escpr2/lib64/cups/filter \
             "$OPT_V2SRC"/opt/Epson/epson-inkjet-printer-escpr2/cups/lib/filter \
             "$OPT_V2SRC"/opt/Epson/epson-inkjet-printer-escpr2/lib/cups/filter \
             "$OPT_V2SRC"/opt/Epson/epson-inkjet-printer-escpr2/lib64/cups/filter \
             "$OPT_V2SRC"/usr/lib/cups/filter "$OPT_V2SRC"/usr/local/lib/cups/filter \
             "$OPT_V2SRC"/src \
             "$OPT_V2SRC"; do
      [ -f "$c/epson-escpr2" ] && { V2_FILT="$c"; break; }
    done
    [ -n "$V2_FILT" ] || die "--v2-src 里没找到 epson-escpr2（应为官方 deb 解压目录或编译树 src/）"
    for c in "$OPT_V2SRC"/opt/epson-inkjet-printer-escpr2/lib64/libescpr2.so.1.0.0 \
             "$OPT_V2SRC"/opt/epson-inkjet-printer-escpr2/lib/libescpr2.so.1.0.0 \
             "$OPT_V2SRC"/opt/Epson/epson-inkjet-printer-escpr2/lib64/libescpr2.so.1.0.0 \
             "$OPT_V2SRC"/opt/Epson/epson-inkjet-printer-escpr2/lib/libescpr2.so.1.0.0 \
             "$OPT_V2SRC"/usr/lib/libescpr2.so.1.0.0 \
             "$OPT_V2SRC"/usr/local/lib/libescpr2.so.1.0.0 \
             "$OPT_V2SRC"/escprlib/.libs/libescpr2.so.1.0.0 \
             "$OPT_V2SRC"/.libs/libescpr2.so.1.0.0; do
      [ -f "$c" ] && { V2_LIB="$c"; break; }
    done
    for c in "$OPT_V2SRC"/opt/epson-inkjet-printer-escpr2/ppds/Epson \
             "$OPT_V2SRC"/opt/epson-inkjet-printer-escpr2/share/cups/model/epson-inkjet-printer-escpr2 \
             "$OPT_V2SRC"/opt/Epson/epson-inkjet-printer-escpr2/ppds/Epson \
             "$OPT_V2SRC"/opt/Epson/epson-inkjet-printer-escpr2/share/cups/model/epson-inkjet-printer-escpr2 \
             "$OPT_V2SRC"/usr/share/cups/model/epson-inkjet-printer-escpr2 \
             "$OPT_V2SRC"/usr/share/cups/model/Epson/epson-inkjet-printer-escpr2 \
             "$OPT_V2SRC"/ppd "$OPT_V2SRC"/ppds/Epson \
             "$OPT_V2SRC"/share/cups/model/epson-inkjet-printer-escpr2; do
      [ -d "$c" ] && { V2_PPD="$c"; break; }
    done
  else
    # 二代表不内置：其目标代码属爱普生 EULA，禁止第三方再分发（见 LICENSES/）
    warn "本包不再内置二代 escpr2（爱普生 EULA 第 3 条禁止再分发其目标代码）"
    warn "需要 L14150/L8050/L18050 等新机支持，请自行下载官方包后装入："
    warn "  https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX"
    warn "  sudo ./install.sh --v2-deb epson-inkjet-printer-escpr2_<ver>_<arch>.deb"
    OPT_SKIP_V2=1
  fi
fi

# 二代的 glibc 需求按二进制里真实引用的最高 GLIBC_ 版本判定，不用固定值一刀切——
# 各官方包差别很大：arm64 1.1.13 只到 2.17（armbian bookworm/bullseye 都能跑），
# amd64/armhf 1.2.35 需要 2.34。取不到符号时回退到按架构的 V2_GLIBC。
bin_glibc_need() {   # $1=ELF 文件 → 最高 GLIBC_x.y（无则空）
  grep -aoE 'GLIBC_[0-9]+(\.[0-9]+)+' "$1" 2>/dev/null \
    | sed 's/GLIBC_//' | sort -uV | tail -1
}
if [ "$OPT_SKIP_V2" = "0" ]; then
  V2_NEED=$(for f in "$V2_FILT/epson-escpr2" "$V2_FILT/epson-escpr-wrapper2" ${V2_LIB:+"$V2_LIB"}; do
              [ -f "$f" ] && bin_glibc_need "$f"
            done | sort -V | tail -1)
  [ -n "$V2_NEED" ] || V2_NEED="$V2_GLIBC"
  if ! glibc_ge "$V2_NEED"; then
    if [ "$OPT_FORCE" = "1" ]; then
      warn "glibc $GLIBC < 二代二进制所需 $V2_NEED，escpr2 会跑不起来（--force 强行继续）"
    else
      warn "glibc $GLIBC < 二代二进制所需 $V2_NEED → 自动跳过二代 escpr2（一代仍可用，L805 就在一代里）"
      OPT_SKIP_V2=1
    fi
  fi
fi

# e_machine：od 按 16 位无符号小端直接读（aarch64=183 / amd64=62 / armhf=40）
elf_mach() { od -An -tu2 -j18 -N2 "$1" 2>/dev/null | tr -d ' '; }
if [ "$OPT_SKIP_V2" = "0" ]; then
  m=$(elf_mach "$V2_FILT/epson-escpr2")
  if [ "${m:-}" != "$ELF_MACH" ]; then
    if [ "$OPT_FORCE" = "1" ]; then warn "二代 filter 架构不符 (e_machine=$m, 需要 $ELF_MACH)，--force 继续"
    else warn "二代 filter 架构不符 (e_machine=$m, 需要 $ELF_MACH) → 跳过二代"; OPT_SKIP_V2=1; fi
  fi
fi

# ---------- 4. CUPS ----------
CUPS_CONFIG=$(command -v cups-config 2>/dev/null || true)
if [ -n "$CUPS_CONFIG" ]; then
  SERVERBIN=$("$CUPS_CONFIG" --serverbin 2>/dev/null || true)
  DATADIR=$("$CUPS_CONFIG" --datadir 2>/dev/null || true)
fi
[ -n "${SERVERBIN:-}" ] && [ -d "$SERVERBIN" ] || SERVERBIN=""
if [ -z "$SERVERBIN" ]; then
  for c in /usr/lib/cups /usr/lib64/cups /usr/local/lib/cups /usr/libexec/cups; do
    [ -d "$c/filter" ] && { SERVERBIN="$c"; break; }
  done
fi
[ -n "$SERVERBIN" ] || die "找不到 CUPS 的 ServerBin，请先装 CUPS：apt install cups"
# cups-config 不一定装（很多精简系统只有 cups 主体），回退时不能拿 ServerBin 的
# 上级目录当 datadir —— 那是 /usr/lib，CUPS 只认 /usr/share/cups
if [ -z "${DATADIR:-}" ] || [ ! -d "$DATADIR" ]; then
  DATADIR=""
  for c in /usr/share/cups /usr/local/share/cups /usr/share/cups-2; do
    [ -d "$c" ] && { DATADIR="$c"; break; }
  done
fi
[ -n "${DATADIR:-}" ] && [ -d "$DATADIR" ] || DATADIR=$(dirname "$SERVERBIN")
MODELDIR="$DATADIR/model"
# CUPS 的 ServerBin 是 .../cups（内含 backend/ filter/ 等），filter 必须落在它的
# filter/ 子目录里。把 filter 直接放 ServerBin 根下，CUPS 一律找不到 -> 装了不打。
case "$SERVERBIN" in
  */filter) FILTERDIR="$SERVERBIN" ;;
  *)        FILTERDIR="$SERVERBIN/filter" ;;
esac
say "ServerBin = $SERVERBIN"
say "FilterDir = $FILTERDIR"
say "ModelDir  = $MODELDIR"

ldconfig -p 2>/dev/null | grep -q 'libcups\.so\.2' || \
  warn "系统缺 libcups.so.2（应随 cups 装）。Debian 12 是 libcups2、13 是 libcups2t64，SONAME 相同"

APT_ESCPR=0
if command -v dpkg >/dev/null 2>&1 && dpkg -s printer-driver-escpr >/dev/null 2>&1; then
  APT_ESCPR=1
  warn "已装 apt 版 printer-driver-escpr；一代二进制沿用系统的，只补二代"
fi

# ---------- 5. 干跑 ----------
if [ "$OPT_DRYRUN" = "1" ]; then
  say "DRY-RUN: 架构 $ARCH / glibc $GLIBC / 一代 $V1_LABEL"
  say "  一代 filter(src) = $SRC1/filter"
  [ "$APT_ESCPR" = "0" ] && say "  一代 → $FILTERDIR/{epson-escpr,epson-escpr-wrapper} + /usr/lib/printer-driver-escpr/"
  [ "$OPT_SKIP_V2" = "0" ] && {
    say "  二代 filter(src) = $V2_FILT"
    say "  二代 → $FILTERDIR/{epson-escpr2,epson-escpr-wrapper2}"
    [ -n "$V2_LIB" ] && say "  二代库 → /usr/local/lib/libescpr2.so.1.0.0 + ldconfig" || say "  二代库 = 静态链接，无需安装"
    say "  二代 PPD = $V2_PPD"
  }
  say "  一代 PPD = $PPD1 ($V1_PPD_N)"
  exit 0
fi

if [ "$OPT_YES" != "1" ]; then
  printf '%s 确认安装？[y/N] ' "$LOG_PREFIX"
  read -r a || a=n
  case "$a" in y|Y|yes|YES) ;; *) say "已取消"; exit 0 ;; esac
fi

# ---------- 6. 清单 ----------
mkdir -p /usr/local/etc || die "无法创建 /usr/local/etc"
: > "$MANIFEST" || die "无法写入 $MANIFEST"
record() { printf '%s\n' "$1" >> "$MANIFEST"; }

install_file() {
  mkdir -p "$(dirname "$2")"
  [ -f "$2" ] && record "$2"
  cp -f "$1" "$2"
  chmod 755 "$2" 2>/dev/null || true
  record "$2"
  say "  + $2"
}

# ---------- 7. 一代 ----------
if [ "$APT_ESCPR" = "0" ]; then
  install_file "$SRC1/filter/epson-escpr"         "$FILTERDIR/epson-escpr"
  install_file "$SRC1/filter/epson-escpr-wrapper" "$FILTERDIR/epson-escpr-wrapper"
  install_file "$SRC1/lib/libescpr.so.1.0.0"      "/usr/lib/printer-driver-escpr/libescpr.so.1.0.0"
  ln -sf libescpr.so.1.0.0 /usr/lib/printer-driver-escpr/libescpr.so.1
  record "/usr/lib/printer-driver-escpr/libescpr.so.1"
else
  say "  = 一代二进制沿用 apt 版"
fi

# ---------- 8. 二代 ----------
if [ "$OPT_SKIP_V2" = "0" ]; then
  install_file "$V2_FILT/epson-escpr2"         "$FILTERDIR/epson-escpr2"
  install_file "$V2_FILT/epson-escpr-wrapper2" "$FILTERDIR/epson-escpr-wrapper2"
  if [ -n "$V2_LIB" ]; then
    install_file "$V2_LIB" "/usr/local/lib/libescpr2.so.1.0.0"
    ln -sf libescpr2.so.1.0.0 /usr/local/lib/libescpr2.so.1
    ln -sf libescpr2.so.1.0.0 /usr/local/lib/libescpr2.so
    record "/usr/local/lib/libescpr2.so.1"; record "/usr/local/lib/libescpr2.so"
    mkdir -p /etc/ld.so.conf.d
    [ -f "$LD_CONF" ] || { printf '/usr/local/lib\n' > "$LD_CONF"; record "$LD_CONF"; }
    if command -v ldconfig >/dev/null 2>&1; then
      ldconfig
      ldconfig -p | grep -q libescpr2 && say "  ✓ ldconfig 已登记 libescpr2" || warn "ldconfig 仍未找到 libescpr2"
    fi
  else
    say "  = 二代 filter 为静态链接，不需要 libescpr2"
  fi
  # 官方 wrapper 把同伴 filter 的绝对目录编译进了二进制（各版本还不一样）：
  #   1.1.x  → /opt/Epson/epson-inkjet-printer-escpr2/lib/cups/filter
  #   1.2.35 → /opt/epson-inkjet-printer-escpr2/lib/cups/filter
  #            或 /opt/epson-inkjet-printer-escpr2/cups/lib/filter
  # 只把二进制放进 ServerBin/filter，wrapper 仍会去 /opt 找 → 打印报 “No such file”。
  # 这里从它自己的字符串里读出那个目录，补一条软链指回真安装位置。
  vd=$(grep -aoE '/[A-Za-z0-9_./-]*/filter' "$FILTERDIR/epson-escpr-wrapper2" 2>/dev/null | sort -u | head -1)
  if [ -n "$vd" ] && [ "$vd" != "$FILTERDIR" ]; then
    mkdir -p "$vd" 2>/dev/null && {
      for b in epson-escpr2 epson-escpr-wrapper2; do
        [ -f "$FILTERDIR/$b" ] || continue
        if [ ! -e "$vd/$b" ]; then
          ln -s "$FILTERDIR/$b" "$vd/$b" 2>/dev/null && { record "$vd/$b"; say "  + $vd/$b → $FILTERDIR/$b"; }
        fi
      done
    }
  fi
fi

# ---------- 9. PPD ----------
count_copy() {  # $1=源目录 $2=目标目录 $3=型号过滤(可空)
  src=$1; dst=$2; filt=${3:-}
  [ -d "$src" ] || { say "  - 跳过 $dst（包内无此目录）"; return 0; }
  mkdir -p "$dst"
  # 先清掉上一版留下的 PPD：1.7.8 ↔ 1.8.10 互换或加 --models 重装时，
  # 残留的旧 PPD 会指向当前 filter 型号表里不存在的机型，导致装完打印报错。
  rm -f "$dst"/*.ppd "$dst"/*.PPD "$dst"/*.ppd.gz "$dst"/*.PPD.gz 2>/dev/null
  n=0
  for f in "$src"/*.ppd "$src"/*.PPD "$src"/*.ppd.gz "$src"/*.PPD.gz; do
    [ -f "$f" ] || continue
    if [ -n "$filt" ]; then
      hit=0
      for m in $filt; do
        if case "$f" in *.gz) zcat "$f";; *) cat "$f";; esac | grep -qiF -- "$m"; then hit=1; break; fi
      done
      [ "$hit" = "1" ] || continue
    fi
    cp -f "$f" "$dst/" && n=$((n+1))
  done
  record "$dst"
  say "  + $dst ($n 个 PPD)"
}

# 官方二代 PPD 的 cupsFilter 写死绝对路径，且各版本还不一样：
#   1.1.x  /opt/Epson/epson-inkjet-printer-escpr2/lib/cups/filter/epson-escpr-wrapper2
#   1.2.35 /opt/epson-inkjet-printer-escpr2/lib/cups/filter/epson-escpr-wrapper2
#          /opt/epson-inkjet-printer-escpr2/cups/lib/filter/epson-escpr-wrapper2
# 本包把 filter 装在 ServerBin/filter，直接沿用它必报
# “文件 /opt/.../epson-escpr-wrapper2 不可用”。改成裸 filter 名，CUPS 自己去 ServerBin/filter 找。
fix_v2_cupsfilter() {   # $1=二代 PPD 目录
  d=$1; [ -d "$d" ] || return 0
  n=0
  for f in "$d"/*.ppd "$d"/*.PPD; do
    [ -f "$f" ] || continue
    if grep -q 'cupsFilter:.*/[^ "]*/epson-escpr-wrapper2' "$f" 2>/dev/null; then
      sed -i 's#\(/[^ "]*\)/epson-escpr-wrapper2#epson-escpr-wrapper2#g' "$f" && n=$((n+1))
    fi
  done
  for f in "$d"/*.ppd.gz "$d"/*.PPD.gz; do
    [ -f "$f" ] || continue
    if zcat "$f" 2>/dev/null | grep -q 'cupsFilter:.*/[^ "]*/epson-escpr-wrapper2'; then
      zcat "$f" | sed 's#\(/[^ "]*\)/epson-escpr-wrapper2#epson-escpr-wrapper2#g' | gzip -c > "$f.new" \
        && mv -f "$f.new" "$f" && n=$((n+1))
    fi
  done
  [ "$n" -gt 0 ] && say "  ✓ $n 个二代 PPD 的 cupsFilter 改成 filter 名（官方 PPD 写死 /opt/... 路径）"
  return 0
}

if [ "$APT_ESCPR" = "0" ] || [ "$OPT_FORCE" = "1" ]; then
  count_copy "$PPD1" "$MODELDIR/epson-inkjet-printer-escpr" "$OPT_MODELS"
else
  say "  = 一代 PPD 沿用 apt 驱动目录（静态 PPD 与它重复，会多出一份型号条目；要装用 --force）"
fi
if [ "$OPT_SKIP_V2" = "0" ]; then
  if [ -n "$V2_PPD" ]; then
    count_copy "$V2_PPD" "$MODELDIR/epson-inkjet-printer-escpr2" "$OPT_MODELS"
    fix_v2_cupsfilter "$MODELDIR/epson-inkjet-printer-escpr2"
  else
    warn "--v2-src 里没有 PPD，二代型号需手动把该 deb 的 ppds/Epson 目录拷到 $MODELDIR/epson-inkjet-printer-escpr2"
  fi
else
  say "  - 跳过二代 PPD（未装二代二进制）"
fi

# ---------- 10. 重启 CUPS ----------
if command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files 2>/dev/null | grep -q '^cups\.service'; then
  systemctl restart cups 2>/dev/null && say "  ✓ systemctl restart cups" \
    || { systemctl restart cups.socket 2>/dev/null && say "  ✓ (socket 激活) restart cups.socket"; }
elif command -v rc-service >/dev/null 2>&1; then
  rc-service cups restart && say "  ✓ rc-service cups restart"
elif command -v service >/dev/null 2>&1; then
  service cups restart && say "  ✓ service cups restart"
else
  warn "没找到可用的服务管理器，请手动重启 cups"
fi

# ---------- 11. 自检 ----------
say "自检:"
say "  一代版本 escpr $V1_LABEL（$V1_PPD_N 个 PPD）"
[ -x "$FILTERDIR/epson-escpr-wrapper" ] && say "  ✓ $FILTERDIR/epson-escpr-wrapper"
[ "$OPT_SKIP_V2" = "0" ] && { [ -x "$FILTERDIR/epson-escpr-wrapper2" ] && say "  ✓ $FILTERDIR/epson-escpr-wrapper2"; }
if command -v lpinfo >/dev/null 2>&1; then
  sleep 1
  n=$(lpinfo -m 2>/dev/null | grep -ci 'epson.*escpr')
  say "  lpinfo 可见 Epson 型号数: ${n:-0}"
  lpinfo -m 2>/dev/null | grep -i 'L805' | head -3 | sed 's/^/    /'
fi

cat <<EOF

安装完成。添加打印机示例（-m 后面写 lpinfo -m 里显示的名字，含 .ppd.gz 的也照抄）:
  lpadmin -p L805   -E -v ipp://打印机IP/ipp/print -m "Epson-L805_Series-epson-escpr-en.ppd"
  lpadmin -p L14150 -E -v ipp://打印机IP/ipp/print -m "Epson-L14150_Series-epson-inkjet-printer-escpr2.ppd.gz"
  lpadmin -d L805
  lpstat -v

卸载: sudo $SRC_DIR/uninstall.sh
EOF
