#configuration
kernel_source=https://android.googlesource.com/kernel/manifest
branch_kernel=common-android15-6.6
defconfig_path=arch/arm64/configs/gki_defconfig
#Kernel clone
repo init -u $kernel_source -b $branch_kernel --depth=1
repo sync -c -j4 --no-tags --optimized-fetch --prune --fail-fast;wait
rm -rf common;wait
git clone https://android.googlesource.com/kernel/common -b deprecated/android15-6.6-2024-08 --depth=1

#kernel setup like remove ABI and bypass
curl -LSs "https://raw.githubusercontent.com/xxblebleblexx/linux_playground/refs/heads/gki/scripts/kernel_setup.sh" | bash

cd common

#rename
wget https://github.com/xxblebleblexx/android_kernel_xiaomi_gale_6.6/commit/e31863df324b2a8659b922e738a7afbb064fe5e2.diff
patch -p1 < e31863df324b2a8659b922e738a7afbb064fe5e2.diff

#disable check_defconfig
wget https://github.com/xxblebleblexx/android_kernel_xiaomi_gale_6.6/commit/b22b72dafed521020549b720bc0d2594843d837e.diff
patch -p1 < b22b72dafed521020549b720bc0d2594843d837e.diff

#SSG
wget https://raw.githubusercontent.com/Moon-Playground/kernel_build_gki/refs/heads/gale/patches/ssg/0001-Import-ssg-from-a05m.patch
patch -p1 < 0001-Import-ssg-from-a05m.patch
echo "CONFIG_MQ_IOSCHED_SSG=y" >> $defconfig_path
echo "CONFIG_MQ_IOSCHED_SSG_CGROUP=y" >> $defconfig_path

#Encore FAS
curl -LSs "https://raw.githubusercontent.com/rem01project/encore_fas/refs/heads/main/kernel/tools/setup.sh" | bash
echo "CONFIG_ENCORE_FAS=y" >> $defconfig_path
echo "CONFIG_UPROBES=y" >> $defconfig_path
cd drivers/encore_fas/ ; git clone -b main --depth=1 https://github.com/xxblebleblexx/KallRecon.git kallrecon
cd ../../

#BakaSU
echo "CONFIG_KSU=y" >> $defconfig_path
curl -LSs "https://raw.githubusercontent.com/Baka-SU/BakaSU/main/kernel/setup.sh" | bash

#end
cd ../

#Run compile
export KBUILD_CFLAGS="-mllvm -enable-ml-inliner=release -mllvm -enable-ml-regalloc=release"
tools/bazel run --config=fast //common:kernel_aarch64_dist -- --destdir=out/dist
