#!/bin/bash
# フェーズ遷移ゲート（REQ対応版）
# PreToolUse hook で実行。前フェーズの承認ファイルがなければブロックする。
#
# 対応する承認フロー（CLAUDE.md Phase番号に準拠）:
#   02_設計書.md を書く前 → Phase 2 承認必要（$REQ-phase-2-approved.txt）
#   03_WBS.md を書く前   → Phase 3 承認必要（$REQ-phase-3-approved.txt）
#   src/REQ-*/ を書く前  → Phase 4 承認必要（$REQ-phase-4-approved.txt）

INPUT=$(cat)

# --- JSON フィールド抽出（jq 非依存: grep/sed で堅牢に取得） ---
json_str() {
    # $1: キー名。 "key":"value" の value を1件取り出す（エスケープ無しの単純文字列前提）
    printf '%s' "$INPUT" \
        | grep -oE "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" \
        | head -1 \
        | sed -E "s/^\"$1\"[[:space:]]*:[[:space:]]*\"//; s/\"$//"
}

TOOL_NAME=$(json_str "tool_name")
FILE_PATH=$(json_str "file_path")
CWD=$(json_str "cwd")

# パス正規化（バックスラッシュ→スラッシュ／重複スラッシュ圧縮）
FILE_PATH=$(printf '%s' "$FILE_PATH" | tr '\\' '/' | tr -s '/')
CWD=$(printf '%s' "$CWD" | tr '\\' '/' | tr -s '/')

# Write/Edit ツール以外はスルー
if [[ "$TOOL_NAME" != "Write" && "$TOOL_NAME" != "Edit" ]]; then
    exit 0
fi

# 除外パターン（フェーズ管理対象外）
if echo "$FILE_PATH" | grep -qE "_REQ-TEMPLATE|_TEMPLATE|src/common|src/utils|src/tools|templates/|knowledge/|guidelines/|\.claude/|Issue/"; then
    exit 0
fi

# REQ番号を抽出（REQ-YYYY-NNN 形式）
REQ_NUMBER=$(echo "$FILE_PATH" | grep -oE 'REQ-[0-9]{4}-[0-9]{3}')

# REQ番号がないファイルはスルー（REQ管理外）
if [[ -z "$REQ_NUMBER" ]]; then
    exit 0
fi

# ファイルパスからフェーズ番号を特定
# 戻り値: 「これから開始するフェーズ」の番号
get_phase() {
    local path="$1"
    if echo "$path" | grep -q "02_設計書"; then
        echo "3"   # Phase 3（設計）開始 → Phase 2 承認が必要
    elif echo "$path" | grep -q "03_WBS"; then
        echo "4"   # Phase 4（WBS）開始 → Phase 3 承認が必要
    elif echo "$path" | grep -qE "src/${REQ_NUMBER}/|src/${REQ_NUMBER}$"; then
        echo "5"   # Phase 5（実装）開始 → Phase 4 承認が必要
    else
        echo "0"   # チェック対象外
    fi
}

PHASE=$(get_phase "$FILE_PATH")

if [[ "$PHASE" == "0" ]]; then
    exit 0
fi

# CWD が取れない場合は file_path からプロジェクトルートを逆算（/documents/ or /src/ の手前）
if [[ -z "$CWD" ]]; then
    ROOT="$FILE_PATH"
    ROOT="${ROOT%/documents/*}"
    ROOT="${ROOT%/src/*}"
    CWD="$ROOT"
fi

APPROVAL_DIR="$CWD/.claude/approvals"

# 前フェーズの承認ファイルを確認
check_prerequisite() {
    local phase="$1"
    local req="$2"

    case $phase in
        3)
            if [[ ! -f "$APPROVAL_DIR/$req-phase-2-approved.txt" ]]; then
                echo "Phase 2（要求定義書）の承認 → /approve-phase $req 2"
            fi
            ;;
        4)
            if [[ ! -f "$APPROVAL_DIR/$req-phase-3-approved.txt" ]]; then
                echo "Phase 3（設計書）の承認 → /approve-phase $req 3"
            fi
            ;;
        5)
            if [[ ! -f "$APPROVAL_DIR/$req-phase-4-approved.txt" ]]; then
                echo "Phase 4（WBS）の承認 → /approve-phase $req 4"
            fi
            ;;
    esac
}

MISSING=$(check_prerequisite "$PHASE" "$REQ_NUMBER")

if [[ -n "$MISSING" ]]; then
    cat >&2 << EOF

============================================================
フェーズ遷移エラー [$REQ_NUMBER]
============================================================
Phase $PHASE を開始するには、以下の承認が必要です:

  $MISSING

承認を受けてから再度実行してください。
============================================================

EOF
    exit 2
fi

exit 0
