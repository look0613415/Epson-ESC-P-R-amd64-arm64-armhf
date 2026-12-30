Epson ESC/P-R 打印驱动 合并包  v1.4.5（amd64 / arm64 / armhf 三架构）
====================================================================

> v1.4.0 起：**一代 escpr 双版本内置**（1.8.10 / 1.7.8），按 glibc 自动选；
> 二代 escpr2 仍**不随包分发**（爱普生 EULA 禁止第三方再分发），需自备官方 deb
> 用 `--v2-deb` / `--v2-src` 装入。许可详情见 `THIRD-PARTY-NOTICES.md` 与 `LICENSES/`。

一、这是什么
------------
把爱普生两代 ESC/P-R CUPS 驱动整合成一个安装器，按 CPU 架构自动选二进制、
按 glibc 自动选一代驱动版本：

  一代 escpr 1.8.10  epson-escpr + epson-escpr-wrapper   libescpr.so.1
                     622 个 PPD（比 1.7.8 多 54 个型号）      随包
                     需 glibc >= 2.38 → Debian 13 / Ubuntu 24.04+

  一代 escpr 1.7.8   同名二进制 + 568 个 PPD                 随包
                     只需 glibc >= 2.17（armhf 更低）→ Debian 11/12、
                     Armbian bookworm、Ubuntu 22.04 及更老系统兜底

  二代 escpr2        epson-escpr2 + epson-escpr-wrapper2
                     L14150 / L8050 / L18050 / L8160 等新机（需自备官方 deb）

两代互相独立（型号表各自内嵌），不能互替；同代的两个版本也不混装——
选中的二进制与同版 PPD 成套安装。

**一代可直接安装的 622 个机型**逐个列在 `SUPPORTED-MODELS.md`（按 18 个系列分组，
★ 标记仅 1.8.10 有的 54 个新机型）。注意 L1800 / L8188 不在任何一代型号表里，
L14150 / L8050 / L18050 等属二代，需自备官方 deb。

二、架构矩阵
-----------------------------------------------
  架构            一代 escpr（随包，GPL-2.0+）                 二代 escpr2（自备）
  ------------    ----------------------------------------     -------------------
  amd64/x86_64    glibc>=2.38 → 1.8.10 + 622 PPD               --v2-deb 官方 deb
                  glibc< 2.38 → 1.7.8  + 568 PPD
  armhf/armv7l    同上（1.7.8 可低到 glibc 2.7）               --v2-deb 官方 deb
  arm64/aarch64   同上（1.8.10 需 2.38）                       --v2-deb 官方 deb

脚本对二代做 ELF 架构校验（amd64=0x3e / arm64=0xb7 / armhf=0x28），
错架构直接拒装；PPD 从官方 deb 自带的 ppds/Epson 目录取，与 filter 同代对齐。

三、安装（三架构同一条命令）
----------------------------
  tar xzf escpr-merged-multiarch-1.4.5.tar.gz
  cd escpr-merged-multiarch-1.4.5
  sudo ./install.sh                      # 自动选一代版本 + 只装一代（默认）
  sudo ./install.sh --v1-new              # 强制 1.8.10（glibc 不够会警告回落）
  sudo ./install.sh --v1-old              # 强制 1.7.8（老系统）
  sudo ./install.sh --models "L805"       # 只装匹配型号，省空间
  sudo ./install.sh --dry-run             # 先看清单不动系统（会打印选中的一代版本）

需要二代机型时，把官方包一起装上：
  sudo ./install.sh --v2-deb epson-inkjet-printer-escpr2_1.2.44_amd64.deb
  # 或先手工解包再指目录
  sudo ./install.sh --v2-src /tmp/v2deb
  # 也可以直接指源码编译树（1.4.4 起支持），见第五节
  sudo ./install.sh --v2-src /tmp/epson-inkjet-printer-escpr2-1.2.35

依赖：cups、libcups2（Debian 13 上是 libcups2t64，SONAME 相同）、coreutils、awk；
装二代另需 dpkg/dpkg-deb。
脚本自动定位 CUPS 的 ServerBin 把 filter 拷进去——原厂包最大的坑就是 filter 落在
/usr/local/lib/cups/filter 而 CUPS 只查 ServerBin，导致“装了但不打印”。

四、二代安装包的获取
--------------------
  官网下载（按机型搜 ESC/P-R 2）：
  https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX
  取 `epson-inkjet-printer-escpr2_<ver>_<arch>.deb`，直接用 --v2-deb 装入。
  本仓库不托管该文件的任何副本，原因见 LICENSES/Epson-escpr2-license-notice.md。
  二代能覆盖哪些机型（291 个，仅记录兼容性事实）见 ESCPR2-MODELS.md。

  拿不到对应架构的 deb（例如 arm64 只有 1.1.13 的 45 个机型）时，用官方**源码包**
  `epson-inkjet-printer-escpr2-1.2.35-1.tar.gz` 在本机编译（自己用，不对外分发）：

    sudo apt install build-essential autoconf automake libtool \
                     libcups2-dev libgnutls28-dev zlib1g-dev
    tar xzf epson-inkjet-printer-escpr2-1.2.35-1.tar.gz && cd epson-inkjet-printer-escpr2-1.2.35
    autoreconf -fi
    ./configure --with-cupsfilterdir="$(cups-config --serverbin)/filter" \
                LIBS="-lcups -lcupsimage -lz -lgnutls"
    make -j4
    sudo ./install.sh --v2-src "$PWD"

  两个必须注意的点：
  1. 上游 `Makefile` 的链接行**没有 -lcups**，不显式给 `LIBS` 会在 wrapper 链接阶段报
     `undefined reference to ppdFindOption / cupsGetPPD / crc32 / gnutls_hash_fast`。
  2. `--with-cupsfilterdir` 必须指到 CUPS 真正的 ServerBin/filter：默认会写成
     `/usr/local/lib/cups/filter`，wrapper 运行时去那里 exec 同伴 filter，就成“装了打不出来”。
     真机实测这套在 armbian（aarch64 / glibc 2.31 / CUPS 2.3.1）上编出 278 机型的 arm64
     二代，装完能打出真 ESC/P-R 流。

五、装完核对
------------
  lpinfo -m | grep -i epson
  lpinfo -m | grep -i L805
  ls -l $(cups-config --serverbin)/epson-escpr*
  lpadmin -p L805 -E -v ipp://192.168.x.x/ipp/print \
          -m "Epson-L805_Series-epson-escpr-en.ppd"
  lpadmin -p L14150 -E -v ipp://192.168.x.x/ipp/print \
          -m "Epson-L14150_Series-epson-inkjet-printer-escpr2.ppd.gz"
  lpstat -v

六、卸载
--------
  sudo ./uninstall.sh
按 /usr/local/etc/escpr-merged.manifest 逐项删，不碰 dpkg 的文件；已装过 apt 版
printer-driver-escpr 的系统，一代二进制会沿用系统的、不覆盖。
注意：PPD 目录 /usr/share/cups/model/epson-inkjet-printer-escpr 两版共用同一个，
先用 1.7.8 装、后来用 1.8.10 装，目录里会留下 1.7.8 独有的旧 PPD（同名文件被覆盖）。
要干净切换：先 uninstall.sh 再装。

七、已知限制
------------
* 二代需自备官方 deb，仓库不提供副本（许可限制，见第九节）。
* 二代 1.2.44 的 amd64/armhf filter 是静态链接（仅依赖 libc/libcups/libcupsimage），
  这两个架构不需要 libescpr2，脚本会跳过库安装并说明。
* 二代的 glibc 门槛**按二进制实际引用的最高 GLIBC_ 符号判定**（不再写死）：arm64 官方
  1.1.13 只需 2.17（Armbian bullseye/bookworm、Ubuntu 20.04 都能跑），amd64/armhf 官方
  1.2.35 需要 2.34。不满足时脚本提示实际所需版本并跳过二代（一代照装）。
* 一代 1.8.10 由 Debian 13 构建，**硬性要求 glibc >= 2.38**。Debian 11/12、
  Armbian bookworm(2.36)、Ubuntu 22.04(2.35) 都装不了，脚本自动回落 1.7.8。
* Debian 的 1.8.10 官方包已把静态 PPD 改成动态生成（/usr/lib/cups/driver/escpr + python3），
  所以本包的 1.8.10 PPD 取自上游源码包 ppd/ 目录，不是从 deb 里拿的。
* Windows 解压 tar.gz 会丢可执行位；请用 tar xzf 在 Linux 上解，或 chmod +x *.sh。

八、内容清单
------------
  install.sh / uninstall.sh / README.txt / LICENSE
  THIRD-PARTY-NOTICES.md              第三方组件许可清单
  SUPPORTED-MODELS.md                 一代可直接安装的 622 个机型清单（按系列分组，★=仅 1.8.10）
  ESCPR2-MODELS.md                    二代 ESC/P-R 2 兼容的 291 个机型清单（仅机型名，不分发代码）
  LICENSE-FIX-PLAN.md                 整改记录（可删除）
  LICENSES/GPL-2.0.txt                GPL-2.0 全文
  LICENSES/Epson-escpr2-license-notice.md   二代许可说明
  sources/                            一代 1.7.8 / 1.8.10 完整对应源代码（GPL-2.0 §3(a)）
  files/common/ppd/escpr/             568 个 PPD（1.7.8）
  files/common/ppd/escpr-1.8.10/      622 个 PPD（1.8.10）
  files/amd64/{filter,lib}            1.7.8 二进制：2 个 filter + libescpr.so.1.0.0
  files/amd64/v10810/{filter,lib}     1.8.10 二进制（arm64 / armhf 同结构）
  （二代二进制与 PPD 不在仓库内，按需用 --v2-deb 自备）

九、许可与来源
--------------
1. 本仓库的安装/卸载脚本与文档：GPL-2.0，见 LICENSE。
2. 一代驱动（escpr 1.8.10 / 1.7.8 二进制与各自 PPD）：Seiko Epson Corporation，
   GPL-2.0 及以上。来源 Debian printer-driver-escpr 与上游源码包。
   对应源码获取：`apt-get source printer-driver-escpr`
   或 http://deb.debian.org/debian/pool/main/e/epson-inkjet-printer-escpr/
   或 https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX
3. 二代驱动（escpr2）：本仓库**不分发**。其目标代码适用爱普生
   SEIKO EPSON CORPORATION SOFTWARE LICENSE AGREEMENT（禁止第三方再分发），
   请自行从官网下载官方包后用 `sudo ./install.sh --v2-deb <deb>` 装入。
4. 逐组件清单与再分发义务见 THIRD-PARTY-NOTICES.md；
   二代许可摘录见 LICENSES/Epson-escpr2-license-notice.md。
5. EPSON、ESC/P-R 为 Seiko Epson Corporation 商标；本包为第三方整合打包，
   与爱普生无隶属、赞助或授权关系，非官方发行版本，不享受爱普生产品保修。

版本：1.4.5（2026-12-30）**合规补齐**：包内新增 `sources/`，随附一代 escpr 1.7.8 与 1.8.10
                       的完整对应源代码（GPL-2.0 §3(a)），源码 PPD 与包内 PPD 逐个比对差异为 0；
                       至此以目标代码形式分发不再需要额外的书面报价
版本：1.4.4（2026-12-30）`--v2-src` 支持直接指**源码编译树**（`src/epson-escpr2`、
                       `src/epson-escpr-wrapper2`、`escprlib/.libs/libescpr2.so.1.0.0`、`ppd/`），
                       不必手工拼目录；另支持 `ppds/Epson`、`share/cups/model/...` 等常见布局。
                       真机 armbian 用源码包编译出 arm64 1.2.35 二代（278 机型）装成功并打出流
版本：1.4.3（2026-12-30）①二代 glibc 门槛改为**读二进制真实符号**（grep GLIBC_ 取最大值），
                       不再按架构写死 2.34；真机 armbian（aarch64 / glibc 2.31）实测 arm64
                       官方 1.1.13 只需 2.17 → 直接可装；②**修二代 PPD 的 cupsFilter**：
                       官方 PPD 写死 /opt/Epson/... 或 /opt/epson-inkjet-printer-escpr2/...
                       绝对路径，装完打印必报"filter 不可用"；现统一改成裸 filter 名
版本：1.4.2（2026-12-30）修 --v2-deb 对**老版/arm64 官方包**的兼容：爱普生 1.1.x 的
                       arm64 包用大写字头目录 /opt/Epson/...、PPD 在 /usr/share/cups/model/Epson/...，
                       原来只认 /opt/epson-inkjet-printer-escpr2/... 会报"没找到 epson-escpr2"；
                       现在两种布局都认（arm64 1.1.13 / armhf 1.2.35 / amd64 1.2.35 实测可装）
版本：1.4.1（2026-12-30）包内补入 SUPPORTED-MODELS.md / ESCPR2-MODELS.md 两份机型清单；
                       修重装时旧 PPD 残留（1.7.8 ↔ 1.8.10 互换、--models 重装后不再留错配型号条目）
版本：1.4.0（2026-12-30）一代升级 1.8.10（622 PPD）+ 保留 1.7.8 双轨、按 glibc 自动选
版本：1.3.0（2026-12-30）二代 escpr2 移出仓库（许可合规）+ 新增 --v2-deb + 声明文件
上一版：1.2.3（2026-12-30）修 ELF 架构比较（od 字节序），amd64/armhf 二代可用
上一版：1.2.2（2026-12-30）修 filter 落点（必须在 ServerBin/filter）+ 实测通过
上一版：1.2.1（2026-12-30）修 ModelDir 回退 + apt 环境去重
上一版：1.2（2026-12-30）二代三架构补齐
上一版：1.1（2026-12-30）多架构布局，二代仅 arm64
