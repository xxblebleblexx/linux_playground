#configuration
kernel_source=https://github.com/xxblebleblexx/android_kernel_xiaomi_gale.git
Anykernel3=https://github.com/xxblebleblexx/Anykernel3-Moonbeam.git
branch_kernel=refactor
defconfig_path=arch/arm64/configs/moonbeam_defconfig
defconfig=moonbeam_defconfig

#Toolchain export
export PATH=$(pwd)/clang/bin:$PATH
export KBUILD_CFLAGS="-mllvm -enable-ml-inliner=release -mllvm -enable-ml-regalloc=release"

#Kernel clone
git clone -b $branch_kernel --depth=1 $kernel_source kernel
cd kernel

#Anykernel3 Gale
git clone -b gale --depth=1 $Anykernel3 mb-cip

#BakaSU
curl -LSs "https://raw.githubusercontent.com/Baka-SU/BakaSU/main/kernel/setup.sh" | bash
echo "CONFIG_KSU=y" >> $defconfig_path

#Encore FAS
curl -LSs "https://raw.githubusercontent.com/rem01project/encore_fas/refs/heads/main/kernel/tools/setup.sh" | bash
echo "CONFIG_ENCORE_FAS=y" >> $defconfig_path
sed -i -e '/include \$(fas_srcdir)\/kallrecon\/deps\.mk/d' \
       -e '/encore_fas-y += \$(addprefix kallrecon\/,\$(DEPS_LIB_OBJS))/d' \
       -e '/ccflags-y += -I\$(fas_srcdir)\/kallrecon\/\$(DEPS_LIB_INCS)/d' \
       -e '/ccflags-y += -std=gnu11 -Wno-declaration-after-statement -Wno-unused-variable \\/{N;d;}' \
       drivers/encore_fas/Makefile


#manual hook
echo "CONFIG_KSU_MANUAL_HOOK=y" >> $defconfig_path
wget https://raw.githubusercontent.com/Moon-Playground/kernel_build/refs/heads/gale/patches/0001-gale-BakaSU-manual-hook.patch
patch -p1 < 0001-gale-BakaSU-manual-hook.patch

#Nomount driver
echo "CONFIG_NOMOUNT=y" >> $defconfig_path
curl -LSs "https://raw.githubusercontent.com/maxsteeel/nomount/refs/heads/dev/kernel/setup.sh" | bash -

#Run compile
make O=out ARCH=arm64 $defconfig; printf "n\n2\n\n\n\nY\n" | make -j$(nproc --all) CC=clang O=out ARCH=arm64 LLVM=1 LLVM_IAS=1 LD=ld.lld AS=llvm-as AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump READELF=llvm-readelf STRIP=llvm-strip
mv out/arch/arm64/boot/Image.gz mb-cip;cd mb-cip;zip -r9 ../mb-cip.zip *
