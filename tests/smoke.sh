#!/usr/bin/env bash
#
# ビルドしたイメージで README の使用例を実行し、出力を確かめる。
# .github/workflows/docker-image.yml から実行する。
#
# 使い方:
#   bash tests/smoke.sh <イメージ名>

set -euo pipefail

IMAGE="${1:?イメージ名を指定してください}"

# check <期待値> <jq の引数>...: README の例と同じ JSON を標準入力で渡し、出力を比べる。
# 変換に通信は要らないため --network none を足す。
check() {
  local expected="$1" actual
  shift
  actual="$(echo '{ "x":1, "y":"c" }' | docker run -i --rm --network none "$IMAGE" "$@")"
  if [ "$actual" != "$expected" ]; then
    printf '出力が期待値と違います (jq %s)\n--- 期待値\n%s\n--- 実際\n%s\n' "$*" "$expected" "$actual" >&2
    exit 1
  fi
  echo "ok - jq $*"
}

check $'{\n  "x": 1,\n  "y": "c"\n}' .
check '{"x":1,"y":"c"}' -c .
check '"c"' -c .y
check 'c' -rc .y
