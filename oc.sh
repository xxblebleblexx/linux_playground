#Toolchain export
export PATH=$(pwd)/clang/bin:$PATH
export KBUILD_CFLAGS="-mllvm -enable-ml-inliner=release -mllvm -enable-ml-regalloc=release"
cd kernel
#OC gpu 1,2Ghz commits
wget https://github.com/deryardi73/android_kernel_xiaomi_fire/commit/6ea00082365d115b88fb14ba0f95c6c190fe0443.diff
patch -p1 < 6ea00082365d115b88fb14ba0f95c6c190fe0443.diff
wget https://github.com/deryardi73/android_kernel_xiaomi_fire/commit/66dd50868e0bf5f0eb1f715caace39ac47eaf258.diff
patch -p1 < 66dd50868e0bf5f0eb1f715caace39ac47eaf258.diff
make -j$(nproc --all) CC=clang O=out ARCH=arm64 LLVM=1 LLVM_IAS=1 LD=ld.lld AS=llvm-as AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump READELF=llvm-readelf STRIP=llvm-strip
mv out/arch/arm64/boot/Image.gz mb-cip;cd mb-cip;zip -r9 ../OC-mb-cip.zip *
