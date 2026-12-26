#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Uncomment a feed source
#sed -i 's/^#\(.*helloworld\)/\1/' feeds.conf.default

# Add a feed source
#echo 'src-git helloworld https://github.com/fw876/helloworld' >>feeds.conf.default
#echo 'src-git passwall https://github.com/xiaorouji/openwrt-passwall' >>feeds.conf.default

# Do not bundle the web terminal. MTK TurboACC does not call ttyd,
# but upstream selects it both as a dependency and a target default.
turboacc_makefile=package/mtk/applications/luci-app-turboacc-mtk/Makefile
mediatek_makefile=target/linux/mediatek/Makefile
if [ -f "$turboacc_makefile" ]; then
  sed -i -E 's/[[:blank:]]+\+luci-app-ttyd([[:blank:]]|$)/\1/g' "$turboacc_makefile" || exit 1
fi
if [ -f "$mediatek_makefile" ]; then
  sed -i -E 's/[[:blank:]]+luci-app-ttyd([[:blank:]]|$)/\1/g' "$mediatek_makefile" || exit 1
fi

# Copy custom local packages into OpenWrt tree so they are available during build
if [ -d "$GITHUB_WORKSPACE/package/luci-compat-keep" ]; then
  mkdir -p package
  cp -r "$GITHUB_WORKSPACE/package/luci-compat-keep" package/
fi

# Maofan's buildable packages are located in its packages/ subdirectory.
maofan_src="$(mktemp -d)" || exit 1
git clone --depth 1 https://github.com/huladabang/luci-theme-maofan.git "$maofan_src" || exit 1
mkdir -p package/maofan || exit 1
cp -a "$maofan_src/packages/." package/maofan/ || exit 1
rm -rf "$maofan_src"
git clone https://github.com/timsaya/luci-app-bandix package/luci-app-bandix
git clone https://github.com/timsaya/openwrt-bandix package/openwrt-bandix
