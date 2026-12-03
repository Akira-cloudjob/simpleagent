---
description: >
  REQの進捗状況を確認・表示する。REQ番号を指定すると詳細表示、
  指定なしで全REQ一覧を表示。「進捗確認」「状況は？」の問いでClaudeが参照してもよい。
argument-hint: "[REQ-YYYY-NNN]"
arguments: [req_number]
allowed-tools:
  - Read
  - Bash(ls *)
  - Bash(cat *)
  - Bash(test *)
---

# /status — REQ進捗確認

## 利用可能なREQ一覧

!`ls documents/`

## 詳細状態

!`test -n "$req_number" && cat "documents/$req_number/00_進捗管理.md" || echo "（REQ番号未指定 — 一覧モードで動作）"`

---

## 表示手順

### REQ番号の指定なし（一覧モード）

上記の「利用可能なREQ一覧」に表示されたフォルダを走査し、各 `00_進捗管理.md` から
現在Phase・ステータス・開始日を読み取って以下の形式で一覧表示する。

```
## REQ進捗一覧

| REQ番号 | 現在Phase | ステータス | 開始日 |
|---------|-----------|-----------|--------|
| REQ-2026-001 | Phase 6 | 🔄 完了報告中 | 2026-06-02 |
| REQ-2026-003 | Phase 7 | ✅ 完了 | 2026-06-20 |

### サマリー
- 進行中: X件
- 完了: X件
```

### REQ番号指定あり（詳細モード）

上記の「詳細状態」に注入された `00_進捗管理.md` の内容をそのまま表示し、
さらに以下を追加する。

**成果物の実在チェック**（各ファイルが実際に存在するか確認）

| Phase | ファイル | 実在 |
|-------|---------|------|
| 1 | `documents/$req_number/ヒアリング記録.md` | 確認 |
| 2 | `documents/$req_number/01_要求定義書.md` | 確認 |
| 3 | `documents/$req_number/02_設計書.md` | 確認 |
| 4 | `documents/$req_number/03_WBS.md` | 確認 |
| 5 | `src/$req_number/README.md` | 確認 |
| 6 | `documents/$req_number/04_完了報告.md` | 確認 |

**次のアクション**として、現在Phaseに応じた操作を案内する。
