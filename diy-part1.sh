#!/bin/bash
#=============================================================
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
# Lisence: MIT
# Author: P3TERX
# Blog: https://p3terx.com
#=============================================================

# fw876/helloworld
#sed -i 's/^#\(.*helloworld\)/\1/' feeds.conf.defaultault

#echo 'src-git helloworld https://github.com/fw876/helloworld' >>feeds.conf.default

#sed -i 's@coolsnowwolf/packages@P3TERX/packages@' feeds.conf.default

#sed -i '$a src-git passwall https://github.com/xiaorouji/openwrt-passwall' feeds.conf.default

#sed -i '$a src-git helloworld https://github.com/P3TERX/helloworld' feeds.conf.default

# ---------------------------------------------------------
# KWall 官方源（kiddin9/openwrt-kwall）
# 仓库内同时提供 luci-app-kwall + sing-box-extended 两个包。
# sing-box-extended 声明 PROVIDES:=sing-box，与 passwall_packages 里的
# sing-box 属于互斥实现，只能留一个；因为已改用 KWall，PassWall 与
# Nikki 的 feed 一并移除，避免包索引里出现重复的 sing-box 提供者。
# 参考：https://github.com/kiddin9/openwrt-kwall
# ---------------------------------------------------------
if ! grep -q '^src-git kwall ' feeds.conf.default; then
  sed -i '1i src-git kwall https://github.com/kiddin9/openwrt-kwall.git;main' feeds.conf.default
fi

# 移除不再编译的 Nikki / PassWall feed（幂等）
sed -i '/^src-git nikki /d' feeds.conf.default
sed -i '/^src-git passwall_luci /d' feeds.conf.default
sed -i '/^src-git passwall_packages /d' feeds.conf.default

if ! grep -q '^src-git kwall ' feeds.conf.default; then
  echo "ERROR: kwall feed not found in feeds.conf.default" >&2
  exit 1
fi
echo "kwall feed ready, nikki/passwall feeds removed"

# ---------------------------------------------------------
# Vantage 主题源（anothaDev/luci-theme-vantage）
# 一个仓库带多个包：luci-theme-vantage（主题）、luci-app-vantage（实时
# 仪表盘首页）、以及可选的 aps / tailscale / traffic / updater 附加包。
# 官方声明支持 OpenWrt 25.12 与 24.10，与当前 24.10 源码树匹配。
# 主题自带 uci-defaults，全新安装时会自动把 luci.main.mediaurlbase
# 指向 /luci-static/vantage，无需额外设置默认主题。
# 参考：https://github.com/anothaDev/luci-theme-vantage
# ---------------------------------------------------------
if ! grep -q '^src-git vantage ' feeds.conf.default; then
  echo 'src-git vantage https://github.com/anothaDev/luci-theme-vantage.git;main' >> feeds.conf.default
fi

# 移除已弃用的 Argon 主题 feed（若有）
sed -i '/^src-git argon /d' feeds.conf.default

if ! grep -q '^src-git vantage ' feeds.conf.default; then
  echo "ERROR: vantage feed not found in feeds.conf.default" >&2
  exit 1
fi
echo "vantage feed ready, argon theme feed removed"
