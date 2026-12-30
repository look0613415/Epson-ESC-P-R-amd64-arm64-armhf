# sources/ —— 对应源代码（GPL-2.0 §3(a)）

本目录存放本仓库分发的 **一代 `escpr` 二进制所对应的完整源代码**，用于满足
GNU GPL v2 第 3 条 a 项：以目标代码形式分发时，随附或同时提供完整对应源代码。

| 文件 | 大小 | SHA256 | 对应二进制作物 |
|---|---|---|---|
| `epson-inkjet-printer-escpr_1.7.8.orig.tar.gz` | 4,809,140 B | `d7744dd75882510c59a380f28358c1cbc47d33ff6dc062583b023ed19678cfdf` | `files/{amd64,arm64,armhf}/{filter,lib}`（默认安装的 1.7.8） |
| `epson-inkjet-printer-escpr_1.8.10.orig.tar.gz` | 5,848,868 B | `05bba6cfff028b46272d8d430dd421491c0c71b9f813ba33d611e3a3dcaa138e` | `files/{amd64,arm64,armhf}/v10810/{filter,lib}`（glibc ≥ 2.38 时的 1.8.10） |

## 来源与一致性核对

- 上游为 Seiko Epson 发布的 GPL-2.0 源码包（`epson-inkjet-printer-escpr`），本目录使用的是
  Debian 归档镜像的同名 orig 包（`deb.debian.org/debian/pool/main/e/epson-inkjet-printer-escpr/`），
  未作任何修改。
- 一致性：源码包内 PPD 与本仓库 PPD 目录逐一比对，**1.7.8 = 568 个、1.8.10 = 622 个，文件名差异 0**；
  另含 `src/*.c`（24 / 21 个）与 `COPYING`（GPL-2.0 全文）。

## 自行编译验证

```bash
tar xzf epson-inkjet-printer-escpr_1.8.10.orig.tar.gz
cd epson-inkjet-printer-escpr-1.8.10
autoreconf -fi
./configure --with-cupsfilterdir="$(cups-config --serverbin)/filter" \
            LIBS="-lcups -lcupsimage -lz -lgnutls"
make -j4
# 产物：src/epson-escpr、src/epson-escpr-wrapper、escprlib/.libs/libescpr.so.1.0.0
```

上游 `Makefile` 的链接行不含 `-lcups`，必须用 `LIBS` 补，否则 wrapper 会在
`ppdFindOption` / `cupsGetPPD` 上报未定义引用；`--with-cupsfilterdir` 不指到真正的
`ServerBin/filter` 会导致「装了但打不出来」。

## 许可

源码与二进制同为 **GPL-2.0**（见包内 `COPYING` 与本仓库 `LICENSE`、`LICENSES/GPL-2.0.txt`）。
再分发本仓库的驱动二进制时，请保留本目录（或同等可得的源码副本）。
