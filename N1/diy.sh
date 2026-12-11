#!/bin/bash
# ==============================================================================
# OpenWrt / ImmortalWrt 编译前自定义脚本 (N1)
# 注意：若需启用下方的第三方插件克隆，请确保本脚本在 make defconfig 之前执行
# ==============================================================================
set -e

# 1. 移除不需要的默认包（按需取消注释）
# rm -rf feeds/packages/net/v2ray-geodata

# 2. 拉取官方源中没有的第三方插件（仅负责下载源码；是否编入固件请在 .config 中设置）
clone_pkg() {
    local repo="$1" dir="package/$2"
    [ -d "$dir" ] || git clone --depth=1 "$repo" "$dir"
}

# clone_pkg "https://github.com/ophub/luci-app-amlogic"          "amlogic"
# clone_pkg "https://github.com/linkease/luci-app-linkease"      "linkease"
# clone_pkg "https://github.com/gdy666/luci-app-lucky.git"       "lucky"
# clone_pkg "https://github.com/SuLingGG/luci-app-uugamebooster" "luci-app-uugamebooster"

# 3. 预置 OpenClash 内核（按需取消注释）
# CLASH_SCRIPT="${GITHUB_WORKSPACE}/N1/preset-clash-core.sh"
# if [ -f "$CLASH_SCRIPT" ]; then
#     chmod +x "$CLASH_SCRIPT"
#     "$CLASH_SCRIPT"
# fi

# 4. 修改系统默认配置（后台 IP、主机名）
sed -i -e 's/192.168.1.1/192.168.1.2/g' \
       -e 's/ImmortalWrt/OpenWrt/g' \
       package/base-files/files/bin/config_generate

# 5. 修改默认主题为 Argon（兼容不同分支的 LuCI Makefile 路径）
for mf in feeds/luci/collections/luci/Makefile feeds/luci/collections/luci-light/Makefile; do
    if [ -f "$mf" ]; then
        sed -i -E 's/luci-theme-(design|bootstrap)/luci-theme-argon/g' "$mf"
    fi
done

# 6. 替换 Argon 主题图标与背景资源（自动定位主题目录并整目录覆盖）
ARGON_SRC="${GITHUB_WORKSPACE}/argon"
ARGON_THEME_DIR=$(find feeds package -maxdepth 4 -type d -name "luci-theme-argon" 2>/dev/null | head -n 1)
if [ -d "$ARGON_SRC" ] && [ -n "$ARGON_THEME_DIR" ] && [ -d "${ARGON_THEME_DIR}/htdocs/luci-static/argon" ]; then
    cp -rf "${ARGON_SRC}/." "${ARGON_THEME_DIR}/htdocs/luci-static/argon/"
fi