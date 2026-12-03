---
description: >
  指定REQの指定Phaseを承認し、次フェーズへの進行を許可する。
  必ずユーザーが明示的に呼び出す。承認は人間の意思決定であり自動実行しない。
disable-model-invocation: true
argument-hint: REQ-YYYY-NNN [フェーズ番号 2-4 または 6]
arguments: [req_number, phase_number]
allowed-tools:
  - Read
  - Agent
  - Bash(cat *)
  - Bash(test *)
  - Bash(mkdir *)
  - Bash(echo *)
  - Bash(date *)
  - Bash(bash .claude/hooks/schema-validate.sh *)
---

# /approve-phase — フェーズ承認

## 現在の進捗状態

!`cat documents/$req_number/00_進捗管理.md`

## 承認ファイル確認

!`test -f ".claude/approvals/$req_number-phase-$phase_number-approved.txt" && echo "⚠️ Phase $phase_number はすでに承認済みです（承認ファイルが存在します）。" || echo "Phase $phase_number は未承認です。承認処理を続行します。"`

---

## 実行手順

REQ番号: **$req_number**
承認フェーズ: **Phase $phase_number**

### 1. 引数の確認

承認可能なPhaseは 2・3・4・6 のみ（承認が必要なフェーズ）。

| Phase | 承認の意味 | 確認する成果物 |
|-------|-----------|--------------|
| 2 | 要求定義書のレビュー完了 | `documents/$req_number/01_要求定義書.md` |
| 3 | 設計書のレビュー完了 | `documents/$req_number/02_設計書.md` |
| 4 | WBSの合意完了 | `documents/$req_number/03_WBS.md` |
| 6 | 完了報告書のレビュー完了 | `documents/$req_number/04_完了報告.md` |

上記以外のPhase番号が指定された場合はエラーを表示して中断する。

### 2. 承認済みチェック

上記の「承認ファイル確認」で「すでに承認済み」と表示された場合は中断し、
ユーザーに確認を求める。

### 3. 成果物の存在確認

承認対象Phaseの成果物ファイルが存在するか確認する。
存在しない場合は中断し、先に成果物を作成するよう案内する。

### 3.5. スキーマ検証（Phase 2・3・4 のみ）

Phase 2・3・4 の承認時は、Bash で検証スクリプトを実行し、必須見出しが揃っているか決定的に確認する。

| phase_number | コマンド |
|-------------|---------|
| 2 | `bash .claude/hooks/schema-validate.sh "documents/$req_number/01_要求定義書.md" ".claude/schemas/01_要求定義書.schema"` |
| 3 | `bash .claude/hooks/schema-validate.sh "documents/$req_number/02_設計書.md" ".claude/schemas/02_設計書.schema"` |
| 4 | `bash .claude/hooks/schema-validate.sh "documents/$req_number/03_WBS.md" ".claude/schemas/03_WBS.schema"` |

exit code 1（検証NG）の場合は**中断**し、不足見出しを追加するよう案内する。
exit code 0 の場合は次のステップへ進む。

### 4. doc-reviewer による品質チェック（Phase 2・3・4 のみ）

Phase 2・3・4 の承認時は、Agent ツールで doc-reviewer サブエージェントを起動し、
成果物の品質を確認してから承認の最終確認に進む。

| phase_number | レビュー対象ファイル |
|-------------|-------------------|
| 2 | `documents/$req_number/01_要求定義書.md` |
| 3 | `documents/$req_number/02_設計書.md` |
| 4 | `documents/$req_number/03_WBS.md` |

```
subagent_type: "doc-reviewer"
prompt: "Phase $phase_number の承認前レビューを行ってください。
対象ファイル: [上記テーブルの対応パス]
REQ番号: $req_number"
```

レビュー判定を表示する。「❌ 差し戻し」でも承認をブロックはしない（人間が最終判断する）。
ただし判定と指摘事項は必ずユーザーに提示してから次のステップへ進む。

### 5. ユーザーへの最終確認

```
## Phase $phase_number 承認確認

成果物: [対象ファイルのパス]

以下を確認してください:
- [ ] 内容をレビューしましたか？
- [ ] 承認基準を満たしていますか？

承認してよろしいですか？ (y/n)
```

ユーザーが `y` 以外を入力した場合は承認せずに終了する。

### 6. 承認ファイルの作成

ユーザーが `y` で承認した場合、以下のコマンドで承認ファイルを作成する。

```bash
mkdir -p .claude/approvals
echo "$(date '+%Y-%m-%d %H:%M:%S') - Approved by user" > .claude/approvals/$req_number-phase-$phase_number-approved.txt
```

### 7. 完了報告

```
## Phase $phase_number 承認完了

承認日時: YYYY-MM-DD HH:MM:SS
承認ファイル: .claude/approvals/$req_number-phase-$phase_number-approved.txt

### 次のステップ
/next-phase $req_number を実行してください。
```
