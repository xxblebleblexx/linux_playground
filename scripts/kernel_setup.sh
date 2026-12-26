TARGET_FILE="${{ github.workspace }}/common/kernel/module/version.c"

sed -i '/bad_version:/{:a;n;/return 0;/{s/return 0;/return 1;/;b};ba}' "$TARGET_FILE"

if ! grep -A 5 "bad_version:" "$TARGET_FILE" | grep -q "return 1;"; then
  echo "Patch failed! 'return 1;' not found at bad_version:" >&2
  grep -A 10 "bad_version:" "$TARGET_FILE" || true
  exit 1
fi
echo "Bypass hack applied to $TARGET_FILE"

#ABI
rm -rf common/android/abi_gki_protected_exports_*

        if ls -1 common/android/abi_gki_protected_exports_* >/dev/null 2>&1; then
          echo "Error: abi_gki_protected_exports_* still exists after removal"
          ls -la common/android/abi_gki_protected_exports_* || true
          exit 1
        fi

        if grep -q '"protected_exports_list"[[:space:]]*:[[:space:]]*"android/abi_gki_protected_exports_aarch64"' common/BUILD.bazel; then
          BEFORE_BUILD_BAZEL_SHA="$(sha256sum common/BUILD.bazel | awk '{print $1}')"
          perl -pi -e 's/^\s*"protected_exports_list"\s*:\s*"android\/abi_gki_protected_exports_aarch64",\s*$//;' common/BUILD.bazel
          AFTER_BUILD_BAZEL_SHA="$(sha256sum common/BUILD.bazel | awk '{print $1}')"
          if [ "$BEFORE_BUILD_BAZEL_SHA" = "$AFTER_BUILD_BAZEL_SHA" ]; then
            echo "Error: common/BUILD.bazel was not modified"
            exit 1
          fi
          if grep -q '"protected_exports_list"[[:space:]]*:[[:space:]]*"android/abi_gki_protected_exports_aarch64"' common/BUILD.bazel; then
            echo "Error: protected_exports_list reference still present in common/BUILD.bazel"
            exit 1
          fi
        fi

        if grep -q '^protected_modules = ' common/modules.bzl; then
          BEFORE_MODULES_BZL_SHA="$(sha256sum common/modules.bzl | awk '{print $1}')"
          sed -i 's/protected_modules = \[.*\]/protected_modules = []/' common/modules.bzl
          AFTER_MODULES_BZL_SHA="$(sha256sum common/modules.bzl | awk '{print $1}')"
          if [ "$BEFORE_MODULES_BZL_SHA" = "$AFTER_MODULES_BZL_SHA" ]; then
            echo "Error: common/modules.bzl was not modified"
            exit 1
          fi
          if ! grep -q '^protected_modules = \[\]' common/modules.bzl; then
            echo "Error: protected_modules was not set to [] in common/modules.bzl"
            exit 1
          fi
        fi
