#!/bin/bash
# フェーズ文書スキーマ検証スクリプト
# 使い方: bash .claude/hooks/schema-validate.sh <対象ファイル> <スキーマファイル>
# 終了コード: 0=OK, 1=NG（必須見出しが不足）

TARGET="$1"
SCHEMA="$2"

if [[ -z "$TARGET" || -z "$SCHEMA" ]]; then
    echo "使い方: schema-validate.sh <対象ファイル> <スキーマファイル>" >&2
    exit 1
fi

if [[ ! -f "$TARGET" ]]; then
    echo "ERROR: ファイルが見つかりません: $TARGET" >&2
    exit 1
fi

if [[ ! -f "$SCHEMA" ]]; then
    echo "ERROR: スキーマファイルが見つかりません: $SCHEMA" >&2
    exit 1
fi

MISSING=()
while IFS= read -r heading; do
    [[ -z "$heading" ]] && continue
    if ! grep -qF "$heading" "$TARGET"; then
        MISSING+=("$heading")
    fi
done < "$SCHEMA"

if [[ ${#MISSING[@]} -gt 0 ]]; then
    cat >&2 << EOF

============================================================
スキーマ検証エラー: $(basename "$TARGET")
============================================================
以下の必須見出しが不足しています:
$(printf '  ✗ %s\n' "${MISSING[@]}")

承認前にこれらのセクションを追加してください。
============================================================
EOF
    exit 1
fi

echo "✅ スキーマ検証OK: $(basename "$TARGET") — 必須見出しがすべて存在します"
exit 0
