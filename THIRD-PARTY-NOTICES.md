# 第三方组件与许可声明（THIRD-PARTY NOTICES）

本文件用于声明本仓库（Epson ESC/P-R 驱动合并包 v1.4.0）中每个组成部分的
版权人与适用许可，以及再分发时必须履行的义务。

> 本文件是事实性许可说明，不构成法律意见。

---

## 0. 关于本仓库自身代码

| 对象 | 版权人 | 许可 |
|---|---|---|
| `install.sh`、`uninstall.sh`、`README.md`、`README.txt`、本文件 | 本仓库作者 | GPL-2.0（与包内一代驱动主体一致，避免声明冲突） |

仓库根目录 `LICENSE` 为 **GNU GPL-2.0**，与包内 GPL-2.0(+) 的一代驱动兼容。
整改过程（原 AGPL-3.0 声明错误 → GPL-2.0，二代移出）见 `LICENSE-FIX-PLAN.md`。

---

## 1. 组件清单

### 1.1 一代驱动 Epson Inkjet Printer Driver (ESC/P-R) 1.8.10

| 路径 | 内容 | 版权人 | 许可 |
|---|---|---|---|
| `files/amd64/v10810/filter/epson-escpr`<br>`files/amd64/v10810/filter/epson-escpr-wrapper`<br>`files/amd64/v10810/lib/libescpr.so.1.0.0` | Debian `printer-driver-escpr` 1.8.10 二进制 | Seiko Epson Corporation | **GPL-2.0+**（上游手册：本软件受 GNU GPL 保护，见 `COPYING`） |
| `files/arm64/v10810/...`、`files/armhf/v10810/...` 同名文件 | 同上，对应架构 | Seiko Epson Corporation | GPL-2.0+ |
| `files/common/ppd/escpr-1.8.10/` 共 622 个 PPD | 来自同版本上游源码包 `epson-inkjet-printer-escpr_1.8.10.orig.tar.gz` 的 `ppd/` | Seiko Epson Corporation（PPD 头：`Copyright (C) Seiko Epson Corporation 2005-2013`） | GPL-2.0+（随源码包分发） |

**运行环境**：1.8.10 二进制由 Debian 13 构建，动态依赖 **glibc >= 2.38**（objdump 实测
最高符号 `GLIBC_2.38`）。Debian 11/12、Armbian bookworm、Ubuntu 22.04 等无法运行，
安装器会自动回落到 1.7.8。Debian 1.8.10 官方包已改为动态 PPD 生成（`/usr/lib/cups/driver/escpr`
+ python3），故本包 PPD 取自上游源码包而非 deb。

### 1.2 一代驱动 Epson Inkjet Printer Driver (ESC/P-R) 1.7.8（兼容兜底）

| 路径 | 内容 | 版权人 | 许可 |
|---|---|---|---|
| `files/amd64/filter/epson-escpr`<br>`files/amd64/filter/epson-escpr-wrapper`<br>`files/amd64/lib/libescpr.so.1.0.0` | Debian `printer-driver-escpr` 1.7.8 二进制 | Seiko Epson Corporation | **GPL-2.0+**（上游手册：本软件受 GNU GPL 保护，见 `COPYING`） |
| `files/arm64/...`、`files/armhf/...` 同名文件 | 同上，对应架构 | Seiko Epson Corporation | GPL-2.0+ |
| `files/common/ppd/escpr/` 共 568 个 PPD | 来自同版本源码包 | Seiko Epson Corporation（PPD 头：`Copyright (c) SEIKO EPSON Corporation. 2009`） | GPL-2.0+（随源码包分发） |

**运行环境**：glibc >= 2.17（armhf 更低）。

**再分发义务（GPL-2.0+）**
1. 随附 GPL-2.0 全文（`LICENSES/GPL-2.0.txt`）。
2. 保留原始版权声明，不得删除或篡改二进制中的版权信息。
3. **必须提供对应源码**：本包只分发二进制、未附源码，属于合规缺口。
   需在仓库中给出源码获取方式（见下）。
4. 不额外增加许可限制。

**一代源码获取**（用于满足 GPL 第 3 条）
- 上游：`https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX`（搜索 ESC/P-R 源码包）
- Debian 源码包（含二进制与全部 PPD）：
  - 1.8.10：`http://deb.debian.org/debian/pool/main/e/epson-inkjet-printer-escpr/`
    中的 `epson-inkjet-printer-escpr_1.8.10.orig.tar.gz` 与 `.debian.tar.xz`
  - 1.7.8：同上目录的历史版本，或 `apt-get source printer-driver-escpr=1.7.8-1`

### 1.3 二代驱动 Epson Inkjet Printer Driver 2 (ESC/P-R) —— 本仓库不分发

| 路径 | 内容 | 版权人 | 许可 |
|---|---|---|---|
| （历史路径，已移除）`files/*/filter/epson-escpr2`、`epson-escpr-wrapper2` | 官方 deb 内**目标代码**（amd64/armhf 静态链接、arm64 动态链接） | Seiko Epson Corporation | **SEIKO EPSON CORPORATION SOFTWARE LICENSE AGREEMENT（COPYING.EPSON）** —— 非开源许可 |
| （历史路径，已移除）`files/arm64/lib/libescpr2.so.1.0.0` | 旧版 aarch64 目标代码库 | Seiko Epson Corporation | 同上 |
| （历史路径，已移除）`files/common/ppd/escpr2-1_2_44/` 291 个 PPD<br>`files/common/ppd/escpr2-legacy/` 278 个 PPD | 官方包内 PPD，头部含 `Copyright (c) SEIKO EPSON Corporation. 2009` | Seiko Epson Corporation | 随官方包，依 Epson 条款 |

> 以上路径自 v1.3.0 起已从 Git 历史与工作树中移除，用户本地备份见 `Y:\escpr2-bak`
> （仅自用，不得再上传到任何公开仓库）。

**二代许可关键事实（取自 Epson 官方手册与 EULA）**
- 包内**源码**部分按 **LGPL-2.1** 分发；包内**目标代码**按 Epson 自有 EULA 分发。
- EULA 第 3 条（Other Rights and Limitations）明确：不得 *rent, lease, **distribute**, lend* 给第三方，
  不得将其放入**可通过公网访问的共享环境**；不得反向工程、不得拆分成单独单元使用。
- 结论：**公开 GitHub 仓库托管二代二进制（含其 PPD）属于未经授权的再分发**，
  这不是"补一份版权声明"能解决的问题，属于授权问题。

**二代合规使用方式（唯一被允许的路径）**
- 由**最终用户**自行从 Epson 官网下载官方 deb/rpm：`https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX`
- 用本包脚本 `sudo ./install.sh --v2-src <解包目录>` 指向用户本地的官方包
- 仓库内**不再托管** `files/*/filter/epson-escpr2*`、`files/*/lib/libescpr2*`、`files/common/ppd/escpr2-*`

### 1.4 CUPS 相关

- 脚本仅调用系统已有的 `cups`、`libcups2`、`coreutils`、`awk`，**不打包、不分发**其代码；
  用户在目标系统上安装，遵循各自发行版许可（CUPS 为 Apache-2.0）。

---

## 2. 商标声明

EPSON、ESC/P-R、Micro Piezo 等为精工爱普生株式会社（Seiko Epson Corporation）的商标或注册商标。
本合并包为**第三方整合打包**，与 Seiko Epson Corporation **无隶属、赞助或授权关系**，
非官方发行版本。名称中对 "Epson" 的使用仅为说明兼容机型的目的（描述性使用）。

---

## 3. 免责声明

本包按"现状"（AS IS）提供，不提供任何明示或默示担保。因使用本包导致的
设备损坏、数据丢失、保修失效或其他损失，由使用者自行承担。
本包不属于爱普生官方发行物，**不享受爱普生产品保修**；非官方渠道驱动/墨水
可能导致保修条款失效。

---

## 4. 目录约定（建议）

```
LICENSES/
├── GPL-2.0.txt          # 一代驱动与脚本
└── Epson-EULA.txt       # 二代 EULA 摘录或官方链接说明（如仍保留二代）
THIRD-PARTY-NOTICES.md   # 本文件
LICENSE                  # 仓库自身许可（建议 GPL-2.0，不要 AGPL）
```
