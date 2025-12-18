#!/usr/bin/env bash

# Copyright (C) 2018 Harsh 'MSF Jarvis' Shandilya
# Copyright (C) 2018 Akhil Narang
# SPDX-License-Identifier: GPL-3.0-only

# TWRP/OrangeFox编译环境搭建脚本（移除adb/fastboot/libreadline-dev）

LATEST_MAKE_VERSION="4.3"
UBUNTU_20_PACKAGES="libncurses5"
UBUNTU_24_PACKAGES="libncurses6"
DEBIAN_PACKAGES="libncurses5"
PACKAGES=""

# 更新系统并安装基础工具
sudo apt update && sudo apt install software-properties-common lsb-release -y

# 识别系统版本
LSB_RELEASE="$(lsb_release -d | cut -d ':' -f 2 | sed -e 's/^[[:space:]]*//')"

# 设置系统特定依赖
if [[ ${LSB_RELEASE} =~ "Ubuntu 20" || ${LSB_RELEASE} =~ "Ubuntu 21" || ${LSB_RELEASE} =~ "Ubuntu 22" ]]; then
    PACKAGES="${UBUNTU_20_PACKAGES}"
elif [[ ${LSB_RELEASE} =~ "Ubuntu 23" || ${LSB_RELEASE} =~ "Ubuntu 24" ]]; then
    PACKAGES="${UBUNTU_24_PACKAGES}"
elif [[ ${LSB_RELEASE} =~ "Debian GNU/Linux 10" || ${LSB_RELEASE} =~ "Debian GNU/Linux 11" ]]; then
    PACKAGES="${DEBIAN_PACKAGES}"
fi

# 安装核心编译依赖（移除adb/fastboot/libreadline-dev）
sudo DEBIAN_FRONTEND=noninteractive \
    apt install \
    # 基础编译工具
    build-essential ccache \
    # 版本控制和下载工具
    git git-lfs gnupg subversion curl wget aria2 \
    # 交叉编译支持
    gcc gcc-multilib g++ g++-multilib \
    # 依赖库和工具
    bc bison flex gperf lib32ncurses-dev lib32z1-dev libc6-dev libcap-dev \
    libexpat1-dev libgmp-dev liblz4-tool liblzma-dev libmpc-dev libmpfr-dev libncurses-dev \
    libsdl1.2-dev libssl-dev libxml2 libxml2-utils lzop pngcrush rsync schedtool squashfs-tools \
    xsltproc zip zlib1g-dev lzip \
    # 系统特定依赖
    ${PACKAGES} -y

# 安装Java环境（TWRP/OrangeFox必须）
echo "安装Java开发环境"
sudo apt install openjdk-11-jdk -y
sudo update-alternatives --set java /usr/lib/jvm/java-11-openjdk-$(dpkg --print-architecture)/bin/java

# 安装Python环境（TWRP/OrangeFox必须）
echo "安装Python环境"
sudo apt install python3 python3-dev python3-pip -y
# 确保python命令指向python3
if ! command -v python &> /dev/null; then
    sudo ln -sf /usr/bin/python3 /usr/bin/python
fi

# 安装额外Python包（TWRP/OrangeFox编译辅助）
echo "安装Python依赖包"
sudo pip3 install twrpdtgen mako

# 安装make（可选，确保使用最新版本）
if [[ "$(command -v make)" ]]; then
    makeversion="$(make -v | head -1 | awk '{print $3}')"
    if [[ ${makeversion} != "${LATEST_MAKE_VERSION}" ]]; then
        echo "Installing make ${LATEST_MAKE_VERSION} instead of ${makeversion}"
        bash "$(dirname "$0")"/make.sh "${LATEST_MAKE_VERSION}"
    fi
fi

# 安装repo工具（同步源码必备）
echo "Installing repo"
sudo curl -L -o /usr/local/bin/repo https://storage.googleapis.com/git-repo-downloads/repo
sudo chmod a+rx /usr/local/bin/repo

# 输出环境配置建议
echo -e "\nTWRP/OrangeFox编译环境已安装完成！以下是编译前的建议配置："
echo "1. 设置环境变量（建议添加到~/.bashrc）："
echo "   export ALLOW_MISSING_DEPENDENCIES=true"
echo "   export USE_CCACHE=1"
echo "   export CCACHE_EXEC=/usr/bin/ccache"
echo "   export CCACHE_SIZE=50G"
echo "   export JACK_SERVER_VM_ARGUMENTS=\"-Dfile.encoding=UTF-8 -XX:+TieredCompilation -Xmx4g\""
echo -e "\n2. 对于OrangeFox特有配置（建议添加到BoardConfig.mk）："
echo "   FOX_USE_TWRP_RECOVERY_IMAGE_BUILDER=1    # 使用TWRP构建系统"
echo "   FOX_AB_DEVICE=1                           # 如果设备是A/B分区"
echo "   FOX_AUTO_BACKUP_LOGCAT=1                  # 自动备份logcat"
echo "   FOX_BUGREPORT=1                           # 启用错误报告功能"
echo -e "\n3. 对于TWRP特有配置（建议添加到BoardConfig.mk）："
echo "   TW_INCLUDE_NTFS_3G=true                   # 支持NTFS格式U盘"
echo "   TW_NO_MOUSE_CURSOR=true                  # 禁用鼠标光标"
echo "   TW_ROTATION=0                             # 设置屏幕旋转（0/90/180/270）"
