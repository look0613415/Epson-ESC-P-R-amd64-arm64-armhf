# Epson ESC/P-R 2（二代 escpr2）兼容机型清单

> 本清单只记录**兼容性事实**：机型名取自爱普生官方 ESC/P-R 2 1.2.44 安装包的 PPD 文件名。
> 仓库**不托管**二代任何目标代码或 PPD —— 依 SEIKO EPSON CORPORATION SOFTWARE LICENSE
> AGREEMENT，第三方不得再分发其目标代码。需要二代机型请自行从官网下载官方 deb，用
> sudo ./install.sh --v2-deb <deb> 装入。

下载入口：https://download.ebz.epson.net/dsc/search/01/search/?OSC=LX

| 统计项 | 数量 |
|---|---|
| 二代 ESC/P-R 2 1.2.44 覆盖机型（去重） | **291** |
| 旧版 aarch64 构建（legacy）覆盖 | 278（291 的子集） |
| 1.2.44 比 legacy 多 | 13（带 ★） |
| 一代 escpr 1.8.10 覆盖（随包分发，见 SUPPORTED-MODELS.md） | 622 |

## WF 系列（商用）（68 个）

- WF-2860_Series　|　WF-2880_Series
- WF-2960_Series　|　WF-2990_Series ★
- WF-3720_Series　|　WF-3730_Series
- WF-3820_Series　|　WF-3920_Series ★
- WF-4720_Series　|　WF-4730_Series
- WF-4740_Series　|　WF-4820_Series
- WF-4830_Series　|　WF-4920_Series ★
- WF-4930_Series ★　|　WF-5930_Series ★
- WF-7210_Series　|　WF-7310_Series
- WF-7710_Series　|　WF-7720_Series
- WF-7820_Series　|　WF-7830_Series
- WF-7840_Series　|　WF-C4310_Series
- WF-C4810_Series　|　WF-C5210_Series
- WF-C5290_Series　|　WF-C5290BA
- WF-C5290BAM　|　WF-C529R_Series
- WF-C529RB　|　WF-C529RBAM
- WF-C5310_Series　|　WF-C5390_Series
- WF-C5390BAM　|　WF-C5710_Series
- WF-C5790_Series　|　WF-C5790BA
- WF-C5790BAM　|　WF-C579R_Series
- WF-C579RB　|　WF-C579RBAM
- WF-C5810_Series　|　WF-C5890_Series
- WF-C5890BAM　|　WF-C5891_Series
- WF-C8190_Series　|　WF-C8190B
- WF-C8610_Series　|　WF-C8690_Series
- WF-C8690B　|　WF-C869R_Series
- WF-C878R_Series　|　WF-C878RB
- WF-C879R_Series　|　WF-C879RB
- WF-C879RBAM　|　WF-M4119_Series
- WF-M4619_Series　|　WF-M5298_Series
- WF-M5299_Series　|　WF-M5299BAM
- WF-M5399_Series　|　WF-M5399BAM
- WF-M5799_Series　|　WF-M5799BAM
- WF-M5899_Series　|　WF-M5899BAM

## ET 系列（EcTank）（57 个）

- ET-14100_Series　|　ET-15000_Series
- ET-16150_Series　|　ET-16600_Series
- ET-16605_Series　|　ET-16650_Series
- ET-16655_Series　|　ET-16680_Series
- ET-16685_Series　|　ET-18100_Series
- ET-2830_Series　|　ET-2840_Series
- ET-2950_Series　|　ET-2980_Series
- ET-3700_Series　|　ET-3710_Series
- ET-3750_Series　|　ET-3760_Series
- ET-3800_Series　|　ET-3830_Series
- ET-3840_Series　|　ET-3850_Series
- ET-3900_Series　|　ET-3930_Series
- ET-3940_Series　|　ET-3950_Series
- ET-4750_Series　|　ET-4760_Series
- ET-4810_Series　|　ET-4850_Series
- ET-4950_Series　|　ET-5150_Series
- ET-5170_Series　|　ET-5180_Series
- ET-5185_Series　|　ET-5800_Series
- ET-5805_Series　|　ET-5850_Series
- ET-5855_Series　|　ET-5880_Series
- ET-5885_Series　|　ET-8500_Series
- ET-8550_Series　|　ET-8700_Series
- ET-M1140_Series　|　ET-M1170_Series
- ET-M1180_Series　|　ET-M1180B
- ET-M16600_Series　|　ET-M16680_Series
- ET-M16685_Series　|　ET-M2140_Series
- ET-M2170_Series　|　ET-M3140_Series
- ET-M3170_Series　|　ET-M3180_Series
- ET-M3180B

## PX 系列（日本国内）（56 个）

- PX-M161T_Series　|　PX-M270FT_Series
- PX-M270T_Series　|　PX-M380F
- PX-M381FL　|　PX-M382F
- PX-M5080F_Series　|　PX-M5081F_Series
- PX-M6010F_Series　|　PX-M6011F_Series
- PX-M6711FT_Series　|　PX-M6712FT_Series
- PX-M680F_Series　|　PX-M7070FX
- PX-M7080FX　|　PX-M7090FX
- PX-M7110F　|　PX-M7110FP
- PX-M7120F　|　PX-M7120FP
- PX-M730F_Series　|　PX-M731F_Series ★
- PX-M780F_Series　|　PX-M781F_Series
- PX-M791FT_Series　|　PX-M8000FX
- PX-M8010FX　|　PX-M880FX
- PX-M884F　|　PX-M885F
- PX-M886FL　|　PX-M887F
- PX-M890FX　|　PX-S161T_Series
- PX-S270T_Series　|　PX-S380
- PX-S381L　|　PX-S382
- PX-S383L　|　PX-S5010_Series
- PX-S5080_Series　|　PX-S6010_Series
- PX-S6710T_Series　|　PX-S7070X
- PX-S7090X　|　PX-S7110
- PX-S7110P　|　PX-S7120
- PX-S7120P　|　PX-S730_Series
- PX-S8010X　|　PX-S880X
- PX-S884　|　PX-S885
- PX-S887　|　PX-S890X

## L 系列（墨仓连供）（30 个）

- L11050_Series　|　L11160_Series
- L14150_Series　|　L15150_Series
- L15160_Series　|　L15180_Series
- L18050_Series　|　L3550_Series
- L3560_Series　|　L4360_Series
- L5590_Series　|　L6160_Series
- L6170_Series　|　L6190_Series
- L6260_Series　|　L6270_Series
- L6290_Series　|　L6360_Series
- L6370_Series　|　L6390_Series
- L6460_Series　|　L6490_Series
- L6499_Series　|　L6550_Series
- L6570_Series　|　L6580_Series
- L8050_Series　|　L8100_Series
- L8160_Series　|　L8180_Series

## EP 系列（17 个）

- EP-50V_Series　|　EP-879A_Series
- EP-880A_Series　|　EP-881A_Series
- EP-882A_Series　|　EP-883A_Series
- EP-884A_Series　|　EP-885A_Series
- EP-886A_Series　|　EP-887A_Series
- EP-889A_Series ★　|　EP-982A3_Series
- EP-988A3_Series ★　|　EP-C7000_Series
- EP-C7000BAM　|　EP-C800_Series
- EP-C800BAM

## EW 系列（墨仓）（15 个）

- EW-559A_Series ★　|　EW-M530F_Series
- EW-M531F_Series ★　|　EW-M5610FT_Series
- EW-M630T_Series　|　EW-M634T_Series
- EW-M638T_Series　|　EW-M670FT_Series
- EW-M674FT_Series　|　EW-M678FT_Series
- EW-M752T_Series　|　EW-M754T_Series
- EW-M757T_Series　|　EW-M873T_Series
- EW-M973A3T_Series

## EC / EM（企业级墨仓）（13 个）

- EC-4020_Series　|　EC-4030_Series
- EC-4040_Series　|　EC-C7000_Series
- EM-C7100_Series　|　EM-C7100BAM
- EM-C800_Series　|　EM-C800BAM
- EM-C8100_Series　|　EM-C8100BAM
- EM-C8101_BA ★　|　EM-C8101_Series
- EM-C8101BAM

## XP 系列（家用多合一）（13 个）

- XP-15000_Series　|　XP-5100_Series
- XP-5150_Series　|　XP-5200_Series
- XP-5250_Series ★　|　XP-6000_Series
- XP-6100_Series　|　XP-8500_Series
- XP-8600_Series　|　XP-8700_Series
- XP-8800_Series　|　XP-970_Series
- XP-980_Series ★

## M 系列（12 个）

- M1050_Series　|　M1140_Series
- M1170_Series　|　M1180_Series
- M15140_Series　|　M15180_Series
- M2050_Series　|　M2140_Series
- M2170_Series　|　M3140_Series
- M3170_Series　|　M3180_Series

## ST 系列（SureLab）（9 个）

- ST-3000_Series　|　ST-4000_Series
- ST-C4100_Series　|　ST-C5000_Series
- ST-C5500_Series　|　ST-C8000_Series
- ST-C8090_Series　|　ST-M1000_Series
- ST-M3000_Series

## 其他（1 个）

- P

## 附：与一代的关系

- 两代型号表**都出现**的机型名：0 个（名字重合，但两代二进制各自内嵌型号表，不能互替）
- 只在**一代**（escpr 1.8.10）：622 个，例如 Artisan_1430, Artisan_630, Artisan_700, Artisan_710, Artisan_720, Artisan_730, Artisan_800, Artisan_810
- 只在**二代**（ESC/P-R 2）：291 个，例如 EC-4020_Series, EC-4030_Series, EC-4040_Series, EC-C7000_Series, EM-C7100_Series, EM-C7100BAM, EM-C800_Series, EM-C800BAM
