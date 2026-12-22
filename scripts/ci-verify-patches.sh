#!/usr/bin/env bash
# Check Blender Android port's four patches individually and in order on a checkout.
# Usage: ci-verify-patches.sh <blender_src_dir> <ref_label> <out_md>
set -uo pipefail

SRC="${1:?src}"; LABEL="${2:?label}"; OUT="${3:?out}"
PORT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SRC"
SHA="$(git rev-parse HEAD)"

order=(
  blender-android-port.patch
  blender-android-saf-native.patch
  blender-android-saf-hook.patch
  blender-android-saf-java.patch
)

idx="$(mktemp /tmp/b-index-XXXXXX)"
rm -f "$idx"
export GIT_INDEX_FILE="$idx"
git read-tree HEAD

declare -A chain_res
chain_ok=1
for p in "${order[@]}"; do
  f="$PORT/patches/$p"
  if [ "$chain_ok" -eq 1 ] && git apply --cached -p1 "$f" 2>/tmp/b_chain.err; then
    chain_res[$p]="✅ 已顺序应用"
  else
    if [ "$chain_ok" -eq 1 ]; then
      msg="$(head -1 /tmp/b_chain.err | tr -d '|' | tr '\n' ' ')"
      chain_res[$p]="❌ \`$msg\`"
      chain_ok=0
    else
      chain_res[$p]="— 前序失败跳过"
    fi
  fi
done
rm -f "$idx"
unset GIT_INDEX_FILE

{
  echo "### Blender 引用：\`$LABEL\`（commit \`$SHA\`）"
  echo ""
  echo "| 顺序 / 补丁 | 单独 --check（原始树） | 按序应用（临时 index） |"
  echo "|---|---|---|"
} > "$OUT"

for p in "${order[@]}"; do
  f="$PORT/patches/$p"
  if git apply -p1 --check "$f" 2>/tmp/b_apply.err; then
    s="✅"
  else
    msg="$(head -2 /tmp/b_apply.err | tr -d '|' | tr '\n' ' ')"
    s="❌ \`$msg\`"
  fi
  echo "| \`$p\` | $s | ${chain_res[$p]} |" >> "$OUT"
done

{
  echo ""
  echo "- \`platform_android_toolchain.cmake\` 存在：$([ -f build_files/cmake/platform/platform_android_toolchain.cmake ] && echo 是 || echo 否)"
  echo "- \`release/android/\` 目录存在：$([ -d release/android ] && echo 是 || echo 否)"
} >> "$OUT"
cat "$OUT"
