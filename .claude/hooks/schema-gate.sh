#!/bin/bash
# 文書スキーマ検証ゲート（PostToolUse: Write|Edit）
# 直前に書き込まれた1ファイルのみを対象に、対応スキーマで必須見出しを検査する。
# jq に依存しない（jq 不在環境でも動くよう grep/sed で file_path を抽出）。
#
# 対象: documents/REQ-YYYY-NNN/NN_*.md で、同名スキーマ .claude/schemas/NN_*.schema が存在する場合のみ。
#   例: documents/REQ-2026-005/05_リリース報告.md → .claude/schemas/05_リリース報告.schema
# それ以外は即 exit 0（何もしない）。必須見出し不足なら exit 2 ＋メッセージで差し戻す。

INPUT=$(cat)

# file_path を抽出（バックスラッシュエスケープにも対応）
FILE_PATH=$(printf '%s' "$INPUT" \
  | grep -oE '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' \
  | head -1 \
  | sed -E 's/^"file_path"[[:space:]]*:[[:space:]]*"//; s/"$//')

[[ -z "$FILE_PATH" ]] && exit 0

# バックスラッシュ→スラッシュ正規化＋重複スラッシュ圧縮
NORM=$(printf '%s' "$FILE_PATH" | tr '\\' '/' | tr -s '/')

# 対象は documents/REQ-YYYY-NNN/NN_*.md のみ
echo "$NORM" | grep -qE 'documents/REQ-[0-9]{4}-[0-9]{3}/[0-9]{2}_[^/]+\.md$' || exit 0

BASE=$(basename "$NORM")               # 例: 05_リリース報告.md
ROOT="${NORM%/documents/*}"            # プロジェクトルートを doc パスから逆算
SCHEMA="$ROOT/.claude/schemas/${BASE%.md}.schema"
VALIDATOR="$ROOT/.claude/hooks/schema-validate.sh"

# 対応スキーマ or 検証器が無ければスルー（00_進捗管理.md 等はここで抜ける）
[[ -f "$SCHEMA" ]] || exit 0
[[ -f "$VALIDATOR" ]] || exit 0

OUTPUT=$(bash "$VALIDATOR" "$NORM" "$SCHEMA" 2>&1)
CODE=$?

if [[ $CODE -ne 0 ]]; then
    cat >&2 << EOF

============================================================
スキーマ検証ゲート [PostToolUse]
============================================================
$OUTPUT

$BASE は必須見出しを満たしていません。上記の不足を追記して修正してください。
============================================================
EOF
    exit 2
fi

exit 0
