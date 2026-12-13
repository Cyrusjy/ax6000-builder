#!/bin/bash
# =============================================================
# 为 chasey-dev/immortalwrt-mt798x-rebase 25.12 添加 SL-3000 (eMMC) 设备支持
# 用法：在 openwrt 源码根目录执行（先复制 dts 到 target/linux/mediatek/dts/）
#
# 25.12 现状（已核实）：
#   - platform.sh 已有 sl,3000-emmc（emmc_do_upgrade + emmc_copy_config）→ 无需改
#   - 02_network 已有 sl,3000-emmc 的接口布局（lan1 lan2 lan3 / wan）→ 只补 MAC
#   - filogic.mk 缺 Device/sl_3000-emmc → 本脚本补
#   - 02_network 的 mediatek_setup_macs 缺 sl,3000-emmc → 本脚本补
# =============================================================
set -e

FILOGIC_MK="target/linux/mediatek/image/filogic.mk"
NETWORK_SCRIPT="target/linux/mediatek/filogic/base-files/etc/board.d/02_network"

# ---------- 1. filogic.mk 添加设备定义 ----------
if ! grep -q "Device/sl_3000-emmc" "$FILOGIC_MK"; then
cat >> "$FILOGIC_MK" << 'EOF'

define Device/sl_3000-emmc
  DEVICE_VENDOR := SL
  DEVICE_MODEL := 3000
  DEVICE_VARIANT := eMMC
  DEVICE_DTS := mt7981b-sl-3000-emmc
  DEVICE_DTS_DIR := ../dts
  SUPPORTED_DEVICES := sl,3000-emmc
  DEVICE_PACKAGES := kmod-mt7915e kmod-mt7981-firmware mt7981-wo-firmware \
	f2fsck losetup mkf2fs kmod-fs-f2fs kmod-mmc
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
endef
TARGET_DEVICES += sl_3000-emmc
EOF
echo "[OK] filogic.mk 添加 sl_3000-emmc"
fi

# ---------- 2. 02_network 补 MAC 配置（interfaces 已有，只补 MAC） ----------
if ! grep -q "sl,3000-emmc)" "$NETWORK_SCRIPT"; then
  python3 - "$NETWORK_SCRIPT" << 'PYEOF'
import sys
path = sys.argv[1]
with open(path) as f:
    content = f.read()

# 在 mediatek_setup_macs 的 case 里加（锚点：zhao,7981r128 分支之后、case 结束前）
anchor = """	zhao,7981r128)
		lan_mac=$(mtd_get_mac_binary "Factory" 0x04)
		wan_mac=$(macaddr_add "$lan_mac" 1)
		label_mac=$lan_mac
		;;
"""
mac_block = """	sl,3000-emmc)
		lan_mac=$(mmc_get_mac_binary factory 0x04)
		wan_mac=$(macaddr_add "$lan_mac" -2)
		label_mac=$lan_mac
		;;
"""
if anchor in content:
    content = content.replace(anchor, anchor + mac_block, 1)
    print("[OK] 02_network 添加 sl,3000-emmc MAC")
else:
    print("[WARN] 未找到 zhao,7981r128 锚点，MAC 配置未插入，请手工加")
    sys.exit(1)

with open(path, "w") as f:
    f.write(content)
PYEOF
else
  echo "[SKIP] 02_network 已有 sl,3000-emmc"
fi

echo ""
echo "===== 验证 ====="
grep -n "sl_3000-emmc\|sl,3000-emmc" "$FILOGIC_MK" "$NETWORK_SCRIPT" || echo "未找到，检查失败"
