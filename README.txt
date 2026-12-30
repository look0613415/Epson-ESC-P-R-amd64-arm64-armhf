Epson ESC/P-R 打印驱动 合并包  v1.3.0（amd64 / arm64 / armhf 三架构）
====================================================================

> v1.3.0 起：**二代 escpr2 不再随包分发**。其目标代码适用爱普生自有软件许可协议
> （禁止第三方再分发），需自备官方 deb 用 `--v2-deb` / `--v2-src` 装入。
> 许可详情见 `THIRD-PARTY-NOTICES.md` 与 `LICENSES/`。

一、这是什么
------------
把爱普生两代 ESC/P-R CUPS 驱动整合成一个安装器，按 CPU 架构自动选二进制；
一代驱动随包提供，二代驱动由用户自备官方安装包后一键装入：

  一代 escpr 1.7.8   epson-escpr + epson-escpr-wrapper   libescpr.so.1
                     L805 / L800 / L1800 / WF 等老机     568 个 PPD（随包）

  二代 escpr2        epson-escpr2 + epson-escpr-wrapper2
                     L14150 / L8050 / L18050 / L8160 等新机（需自备官方 deb）

两代互相独立（型号表各自内嵌），不能互替。

二、架构矩阵
-----------------------------------------------
  架构            一代 escpr（随包，GPL-2.0+）     二代 escpr2（自备官方包）
  ------------    -----------------------------   ---------------------------
  amd64/x86_64    Debian 1.7.8 二进制 + 568 PPD    --v2-deb 官方 1.2.44 deb
  armhf/armv7l    Debian 1.7.8 二进制 + 568 PPD    --v2-deb 官方 1.2.44 deb
  arm64/aarch64   Debian 1.7.8 二进制 + 568 PPD    --v2-deb 官方 aarch64 deb

脚本对二代做 ELF 架构校验（amd64=0x3e / arm64=0xb7 / armhf=0x28），
错架构直接拒装；PPD 从官方 deb 自带的 ppds/Epson 目录取，与 filter 同代对齐。

三、安装（三架构同一条命令）
----------------------------
  tar xzf escpr-merged-multiarch-1.3.tar.gz
  cd escpr-merged-multiarch-1.3
  sudo ./install.sh                      # 只装一代（默认）
  sudo ./install.sh --models "L805"       # 只装匹配型号，省空间
  sudo ./install.sh --dry-run             # 先看清单不动系统

需要二代机型时，把官方包一起装上：
  sudo ./install.sh --v2-deb epson-inkjet-printer-escpr2_1.2.44_amd64.deb
  # 或先手工解包再指目录
  sudo ./install.sh --v2-src /tmp/v2deb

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

七、已知限制
------------
* 二代需自备官方 deb，仓库不提供副本（许可限制，见第九节）。
* 二代 1.2.44 的 amd64/armhf filter 是静态链接（仅依赖 libc/libcups/libcupsimage），
  这两个架构不需要 libescpr2，脚本会跳过库安装并说明。
* 二代需要 glibc >= 2.34（arm64 旧版同要求），不满足时脚本自动跳过二代（一代照装）。
* 一代 1.7.8 只要求 glibc 2.17（armhf 更低到 2.7），老 Armbian 也能跑。
* Windows 解压 tar.gz 会丢可执行位；请用 tar xzf 在 Linux 上解，或 chmod +x *.sh。

八、内容清单
------------
  install.sh / uninstall.sh / README.txt / LICENSE
  THIRD-PARTY-NOTICES.md              第三方组件许可清单
  LICENSE-FIX-PLAN.md                 整改记录（可删除）
  LICENSES/GPL-2.0.txt                GPL-2.0 全文
  LICENSES/Epson-escpr2-license-notice.md   二代许可说明
  files/common/ppd/escpr/             568 个一代 PPD
  files/amd64/{filter,lib}            一代 2 个 filter + libescpr.so.1.0.0
  files/armhf/{filter,lib}            同上
  files/arm64/{filter,lib}            同上
  （二代二进制与 PPD 不在仓库内，按需用 --v2-deb 自备）

九、许可与来源
--------------
1. 本仓库的安装/卸载脚本与文档：GPL-2.0，见 LICENSE。
2. 一代驱动（escpr 1.7.8 二进制、568 个 PPD）：Seiko Epson Corporation，
   GPL-2.0 及以上。来源 Debian printer-driver-escpr / 爱普生官方源码包。
   对应源码获取：`apt-get source printer-driver-escpr`
   或 https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX
3. 二代驱动（escpr2）：本仓库**不分发**。其目标代码适用爱普生
   SEIKO EPSON CORPORATION SOFTWARE LICENSE AGREEMENT（禁止第三方再分发），
   请自行从官网下载官方包后用 `sudo ./install.sh --v2-deb <deb>` 装入。
4. 逐组件清单与再分发义务见 THIRD-PARTY-NOTICES.md；
   二代许可摘录见 LICENSES/Epson-escpr2-license-notice.md。
5. EPSON、ESC/P-R 为 Seiko Epson Corporation 商标；本包为第三方整合打包，
   与爱普生无隶属、赞助或授权关系，非官方发行版本，不享受爱普生产品保修。

版本：1.3.0（2026-12-30）二代 escpr2 移出仓库（许可合规）+ 新增 --v2-deb + 声明文件
上一版：1.2.3（2026-12-30）修 ELF 架构比较（od 字节序），amd64/armhf 二代可用
上一版：1.2.2（2026-12-30）修 filter 落点（必须在 ServerBin/filter）+ 实测通过
上一版：1.2.1（2026-12-30）修 ModelDir 回退 + apt 环境去重
上一版：1.2（2026-12-30）二代三架构补齐
上一版：1.1（2026-12-30）多架构布局，二代仅 arm64
