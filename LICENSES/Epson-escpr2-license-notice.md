二代驱动 Epson Inkjet Printer Driver 2（ESC/P-R）的许可情况说明
================================================================

本仓库不再包含、也不再分发二代驱动（epson-escpr2 / epson-escpr-wrapper2 /
libescpr2）及其 PPD 文件。原因如下。

一、许可构成（据爱普生官方手册）
--------------------------------
https://download.ebz.epson.net/man/linux/escpr2.html

  「This package includes source codes which are distributed under GNU Lesser
    General Public License v2.1 (COPYING.LIB). This package also includes objects
    codes which are distributed under the conditions of SEIKO EPSON CORPORATION
    SOFTWARE LICENSE AGREEMENT (COPYING.EPSON).」

即：源码部分为 LGPL-2.1；**目标代码（二进制）适用爱普生自有软件许可协议**，
不是开源许可。

二、关键限制条款（EULA 第 3 条 Other Rights and Limitations 摘录）
------------------------------------------------------------------
https://download.ebz.epson.net/la/linux/inkjet_for_linux.html

  「You may not rent, lease, distribute, lend the Software to third parties or
    incorporate the Software into a revenue generating product or service. ...
    Further, you agree not to place the Software onto or into a shared environment
    accessible via a public network such as the Internet or otherwise accessible
    by others outside the single location ...」

对应中文含义：
  · 不得将本软件出租、出借、**分发**、借贷给第三方；
  · 不得将其放入可通过公网访问的共享环境；
  · 不得反向工程、反编译、拆分其组件另作他用。

三、因此
--------
1. 任何公开仓库/网盘托管二代二进制或其 PPD，都属于未经授权的再分发。
2. 授权缺失无法通过补充版权声明弥补，只能停止分发。
3. 合法路径只有一条：由最终用户自行从爱普生官网下载官方安装包，在本机解包后
   交给本仓库脚本安装。

   下载：https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX
   安装：
     dpkg-deb -x epson-inkjet-printer-escpr2_<ver>_<arch>.deb /tmp/v2deb
     sudo ./install.sh --v2-src /tmp/v2deb
   或：
     sudo ./install.sh --v2-deb epson-inkjet-printer-escpr2_<ver>_<arch>.deb

四、LGPL-2.1 部分
-----------------
二代源码中按 LGPL-2.1 发布的部分，其源码可向爱普生索取或在上述下载页获取。
本仓库未修改、也未分发这些源码。

五、商标
--------
EPSON、ESC/P-R 为精工爱普生株式会社的商标或注册商标。本合并包为第三方整合
打包，与 Seiko Epson Corporation 无隶属、赞助或授权关系，非官方发行版本。
