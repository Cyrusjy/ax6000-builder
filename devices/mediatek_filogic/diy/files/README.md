# files/ —— SL-3000 无线校准兜底文件（可选）

本目录会被 workflow 复制进镜像根（`openwrt/files/` → 打包进固件）。

## 为什么要

25.12 的 dts 用 `nvmem-cells = <&eeprom_factory_0>` 从 **NOR Factory 分区** 读无线校准。
正常情况（出厂 NOR 未清空）**不需要** 本目录任何文件。

只有当 NOR Factory 被擦空/损坏时，mt76 驱动才会退回内核 firmware loader
按文件名找兜底 eeprom，此时才需要下面这些文件。

## 需要你手动复制的二进制（我生成不了，来自 wuhanhao456 仓库）

源仓库：`wuhanhao456/sl3000-openwrt` → `devices/mediatek_filogic/diy/files/lib/firmware/`

| 目标路径（本目录下） | 源文件 | 说明 | 优先级 |
| --- | --- | --- | --- |
| `lib/firmware/mediatek/mt7981_eeprom_mt7976_dbdc.bin` | `mediatek/mt7981_eeprom_mt7976_dbdc.bin` | 5G（MT7976 DBDC）兜底 eeprom，4KB，sha1 `3bf6467735c521cd2a5df332b4b8f6432b749e4d` | 建议 |
| `lib/firmware/MT7981_iPAiLNA_EEPROM.bin` | `MT7981_iPAiLNA_EEPROM.bin` | 2.4G 兜底 eeprom（iPA/iLNA，与上面同内容） | 可选 |
| `lib/firmware/7981_WACPU_RAM_CODE_release.bin` 等 WED 固件 | 同名 | MTK WED 加速固件（openwrt 的 `mt7981-wo-firmware` 包已带开源版，通常无需） | 仅调试 |

> 注：`mt7981_eeprom_mt7976_dbdc.bin` 与 `MT7981_iPAiLNA_EEPROM.bin` 内容完全相同
> （sha1 都是 `3bf6467735c521cd2a5df332b4b8f6432b749e4d`），说明 SL-3000 用的是 iPA/iLNA 方案。

## 放置后的目录结构

```
devices/mediatek_filogic/diy/files/
└── lib/firmware/
    ├── mediatek/
    │   └── mt7981_eeprom_mt7976_dbdc.bin   ← 建议放这个
    └── MT7981_iPAiLNA_EEPROM.bin            ← 可选
```

## 刷机用的二进制（不进镜像，另放）

刷机流程（README 主文档有）需要的 `spinor_fip_by.bin`、`mmcblk0_GPT_bydd.bin`、
`nl_wr8103-sysbackup-ssh.bin` 来自 wuhanhao456 仓库 `flash-files/`，**不要** 放进本目录。
