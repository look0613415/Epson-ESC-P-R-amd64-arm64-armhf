# 版权与许可整改方案（现状 → 目标 → 操作）

对象：`look0613415/Epson-ESC-P-R-amd64-arm64-armhf`（本地 `Y:\Epson-ESC-P-R-amd64-arm64-armhf`）
本文件是操作清单，配合 `THIRD-PARTY-NOTICES.md` 使用。

---

## 一、当前存在的问题（按严重程度）

### P1（必须处理）二代 escpr2 二进制与 PPD 属于未经授权再分发
- 依据：Epson 官方手册写明二代包内**目标代码**适用 `COPYING.EPSON`（SEIKO EPSON SOFTWARE
  LICENSE AGREEMENT），仅源码部分为 LGPL-2.1。
- EULA 第 3 条禁止：*distribute / lend* 给第三方、放入**公网可访问的共享环境**。
- 公开 GitHub 仓库托管 `epson-escpr2`、`epson-escpr-wrapper2`、`libescpr2.so.1.0.0`
  以及 `files/common/ppd/escpr2-*` → 直接命中禁止条款。
- 定性：**授权缺失**，不是"署名不全"。补版权声明无法使其合法，只能停止再分发。

### P2（必须处理）仓库 LICENSE 用 AGPL-3.0 覆盖整包
- 包内一代驱动是 GPL-2.0(+)，AGPL-3.0 与 GPL-2.0 不兼容，不能整体以 AGPLv3 分发。
- 同时 AGPL 的"网络服务需开源"义务与该项目形态无关，声明与实际不符，容易被判定为许可混乱。

### P3（应处理）一代 GPL 二进制缺合规配套
- 只分发二进制，未随附 GPL-2.0 全文、未给出对应源码获取途径。
- GPL 允许以二进制再分发，但要求能获得对应源码（或书面提供承诺）。

### P4（建议处理）已推送的历史里仍留有上述文件
- 工作区删除不等于仓库干净，`git` 历史中依旧完整保存 escpr2 二进制与 PPD，
  任何人 clone 都能取回。收到投诉后必须重写历史或重建仓库。

---

## 二、目标状态（推荐方案 A）

仓库只托管"自己的东西"：脚本 + 文档 + 一代 GPL 部分（可选），二代一律由用户自取。

```
仓库根/
├── LICENSE                  # GPL-2.0（替换现在的 AGPL）
├── THIRD-PARTY-NOTICES.md   # 已生成
├── LICENSES/
│   ├── GPL-2.0.txt
│   └── Epson-escpr2-EULA.txt（链接 + 摘录）
├── README.md / README.txt   # 增加"许可与来源"一节
├── install.sh / uninstall.sh
└── files/
    ├── amd64/{filter,lib}   # 仅一代 escpr
    ├── arm64/{filter,lib}   # 仅一代 escpr
    ├── armhf/{filter,lib}   # 仅一代 escpr
    └── common/ppd/escpr/    # 568 个一代 PPD
```

二代改用 `install.sh --v2-src` 指向用户本地官方 deb；脚本可再补一个
`--v2-deb <文件路径>`（自动 `dpkg-deb -x` 再走 `--v2-src`），体验更好且完全合规。

---

## 三、操作步骤

### 步骤 1：把二代文件移出仓库（先备份到仓库外）

```powershell
# 在 Y:\Epson-ESC-P-R-amd64-arm64-armhf 下执行
$bak = 'Y:\escpr2-bak'
New-Item -ItemType Directory -Force $bak | Out-Null
Copy-Item files\common\ppd\escpr2-1_2_44 $bak -Recurse -Force
Copy-Item files\common\ppd\escpr2-legacy  $bak -Recurse -Force
New-Item -ItemType Directory -Force "$bak\amd64","$bak\armhf","$bak\arm64" | Out-Null
Copy-Item files\amd64\filter\epson-escpr2,files\amd64\filter\epson-escpr-wrapper2 "$bak\amd64" -Force
Copy-Item files\armhf\filter\epson-escpr2,files\armhf\filter\epson-escpr-wrapper2 "$bak\armhf" -Force
Copy-Item files\arm64\filter\epson-escpr2,files\arm64\filter\epson-escpr-wrapper2,files\arm64\lib\libescpr2.so.1.0.0 "$bak\arm64" -Force
```

——确认备份完整性后再删仓库内副本（删除有风险，建议逐项确认）：

```powershell
Remove-Item files\common\ppd\escpr2-1_2_44 -Recurse -Force
Remove-Item files\common\ppd\escpr2-legacy  -Recurse -Force
Remove-Item files\amd64\filter\epson-escpr2,files\amd64\filter\epson-escpr-wrapper2 -Force
Remove-Item files\armhf\filter\epson-escpr2,files\armhf\filter\epson-escpr-wrapper2 -Force
Remove-Item files\arm64\filter\epson-escpr2,files\arm64\filter\epson-escpr-wrapper2,files\arm64\lib\libescpr2.so.1.0.0 -Force
```

### 步骤 2：加 `.gitignore` 防止再次误提交

```gitignore
# 二代驱动为爱普生保留版权目标代码，不得入库
files/*/filter/epson-escpr2
files/*/filter/epson-escpr-wrapper2
files/*/lib/libescpr2.so*
files/common/ppd/escpr2-1_2_44/
files/common/ppd/escpr2-legacy/
*.deb
*.rpm
```

### 步骤 3：替换 LICENSE 为 GPL-2.0

```powershell
# 从 GitHub Desktop 自带 git 取 GPL 文本目录，或直接下载
Invoke-WebRequest https://www.gnu.org/licenses/old-licenses/gpl-2.0.txt -OutFile LICENSE
New-Item -ItemType Directory -Force LICENSES | Out-Null
Copy-Item LICENSE LICENSES\GPL-2.0.txt
```

### 步骤 4：README 增加"许可与来源"一节（可直接粘贴）

```markdown
九、许可与来源
--------------
1. 本仓库的安装/卸载脚本与文档：GPL-2.0。
2. 一代驱动（escpr 1.7.8 二进制、568 个 PPD）：Seiko Epson Corporation，
   GPL-2.0 及以上，来源 Debian printer-driver-escpr / 爱普生官方源码包。
   对应源码获取：apt-get source printer-driver-escpr，
   或 https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX
3. 二代驱动（escpr2）：本仓库**不再分发**。其目标代码适用爱普生
   SEIKO EPSON SOFTWARE LICENSE AGREEMENT，禁止第三方再分发，
   请自行从爱普生官网下载官方包后使用 `sudo ./install.sh --v2-src <解包目录>`。
4. 详细组件清单与义务见 THIRD-PARTY-NOTICES.md。
5. EPSON 为 Seiko Epson Corporation 商标；本包为第三方整合打包，
   与爱普生无隶属或授权关系，非官方发行版本。
```

### 步骤 5：清理 git 历史（关键，否则等于没删）

已推送过的仓库，删工作区文件后历史里仍能取回。二选一：

- **方案 a（简单，推荐）**：删除远端仓库重建，只推干净的新历史。
- **方案 b（保留 star/issue）**：用 `git filter-repo` 重写历史后强推。

```powershell
# 方案 b
pip install git-filter-repo
$git = 'C:\Users\User\AppData\Local\GitHubDesktop\app-4.0.1\resources\app\git\cmd\git.exe'
& $git -C 'Y:\Epson-ESC-P-R-amd64-arm64-armhf' filter-repo --force `
  --path files/common/ppd/escpr2-1_2_44 --path files/common/ppd/escpr2-legacy `
  --path files/amd64/filter/epson-escpr2 --path files/amd64/filter/epson-escpr-wrapper2 `
  --path files/armhf/filter/epson-escpr2 --path files/armhf/filter/epson-escpr-wrapper2 `
  --path files/arm64/filter/epson-escpr2 --path files/arm64/filter/epson-escpr-wrapper2 `
  --path files/arm64/lib/libescpr2.so.1.0.0 --invert-paths
```

重写后需要重新绑定远端并强推（`--force`）；强推会让已有 clone 失效，需在 README 说明。
GitHub 上旧提交仍可能通过缓存/PR 引用访问，必要时联系 GitHub Support 清理。

---

## 四、如果已经收到投诉/通知

处理顺序（先止损再补材料）：

1. **立刻**把仓库改为 Private，或临时清空 release/附件下载。
2. 确认投诉方身份与诉求（Epson 官方 / 代理律师 / 平台通知），保留通知原文。
3. 按上面步骤 1–5 移除二代内容并清理历史。
4. 补齐 GPL 合规材料（许可证全文 + 源码获取口径）。
5. 回复通知：说明已停止再分发、已清理历史、现仅保留 GPL 合法部分。
6. 如确需分发二代，仅能走"用户自取官方包"路径，不得再托管。

**不要**只补一段版权声明就继续托管二代二进制——声明不能替代授权。

---

## 五、备选方案对比

| 方案 | 做法 | 合规性 | 用户体验 | 风险 |
|---|---|---|---|---|
| A（推荐） | 仓库只留脚本+一代+文档，二代用户自取 | 合规 | 略差（多一步下载） | 低 |
| B | 保留一代（补源码/许可证全文），二代移出 | 合规 | 中 | 低 |
| C | 全保留，仅补版权声明 | **不合规** | 最好 | 高：可能被 DMCA/律师函下架 |
| D | 完全私有，只自己用 | 合规（自用不受再分发条款约束） | — | 无 |

> 注：自用（不对外分发）不涉及再分发条款；一旦公开发布即适用。

---

## 六、执行记录（2026-12-30，方案 B 已落地）

| 步骤 | 状态 |
|---|---|
| 1 二代文件备份到 `Y:\escpr2-bak`（576 个文件，SHA256 全部校验一致，46.2 MB） | ✅ |
| 2 从仓库删除 576 个二代文件（三架构 filter/lib + 291/278 个 PPD） | ✅ |
| 3 新增 `.gitignore`、`.gitattributes`（脚本强制 LF） | ✅ |
| 4 `LICENSE` 换为 GPL-2.0，`LICENSES/GPL-2.0.txt` | ✅ |
| 5 新增 `THIRD-PARTY-NOTICES.md`、`LICENSES/Epson-escpr2-license-notice.md` | ✅ |
| 6 `install.sh` 升 v1.3.0：新增 `--v2-deb`，无二代来源时提示自行下载；`sh -n` 语法校验通过 | ✅ |
| 7 `README.md` / `README.txt` 增加"九、许可与来源" | ✅ |
| 8 本地提交（`f55ebe3`） | ✅ |
| 9 推送远端 | ⏳ 待确认 |
| 10 清理 git 历史中的二代文件（`filter-repo` 或重建仓库） | ⏳ 待确认 |

**剩余两步的顺序建议**：先清历史，再推送——这样远端从头到尾不会出现含二代文件的提交。
本仓库历史只有 2 条（`Initial commit`、`ARM64已确认`），最省事的做法是备份 `.git` 后
重建：删 `.git` → `git init` → 单次提交 → 强推，代价只是丢掉这两条旧提交记录。

