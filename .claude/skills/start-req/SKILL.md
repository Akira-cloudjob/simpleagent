---
description: >
  新規REQを開始しPhase 0を実行する。ユーザーから新しい依頼を受けたとき、
  またはREQ番号を採番してフォルダを作成するときに使用。
  必ずユーザーが明示的に呼び出す。
disable-model-invocation: true
argument-hint: REQ-YYYY-NNN [Issue番号]
arguments: [req_number, issue_number]
allowed-tools:
  - Read
  - Write
  - Bash(mkdir *)
  - Bash(cat *)
---

# /start-req — Phase 0 実行

## 現在のIssue一覧

!`cat Issue/Issue-list.md`

---

## 実行手順

REQ番号: **$req_number**
関連Issue: $issue_number

### 1. Issue確認

上記のIssue一覧を確認し、以下を把握する。

- `$issue_number` が指定されている場合：該当Issueの内容・優先度を確認する
- 指定がない場合：Open状態のP0/P1 Issueを確認し、今回の依頼との関連を確認する

### 2. フォルダ作成

以下の2つのフォルダを作成する。

```
documents/$req_number/   # エージェント作成の成果物（ヒアリング記録・要求定義書 等）
inputs/$req_number/      # 依頼者が持ち込む外部資料の置き場（無ければ空でよい）
```

> ヒアリング記録（Phase 1 成果物）は `documents/$req_number/ヒアリング記録.md` に作成する。
> `inputs/` はユーザー持ち込みの外部ファイル専用。

### 3. 進捗管理ファイル作成

`documents/$req_number/00_進捗管理.md` を以下の内容で作成する。

```markdown
# $req_number 進捗管理

## 基本情報

| 項目 | 内容 |
|------|------|
| REQ番号 | $req_number |
| 開始日 | （本日の日付） |
| 関連Issue | $issue_number |
| ステータス | Phase 1 進行中 |

## Phase状態

| Phase | 成果物 | 状態 | 承認日 |
|-------|--------|------|--------|
| 0 | 依頼受領 | ✅ | （本日の日付） |
| 1 | ヒアリング | 🔄 | - |
| 2 | 要求定義書 | ⏳ | - |
| 3 | 設計書 | ⏳ | - |
| 4 | WBS | ⏳ | - |
| 5 | 成果物 | ⏳ | - |
| 6 | 完了報告 | ⏳ | - |
| 7 | Issue管理 | ⏳ | - |

## 状態凡例
- ✅ 完了
- 🔄 進行中
- ⏳ 未着手
- ⛔ ブロック中

## 作業ログ

### Phase 0（依頼受領）
- フォルダ作成: inputs/$req_number/, documents/$req_number/
- 関連Issue: $issue_number
```

### 4. Issue更新（Issue番号指定時のみ）

`$issue_number` が指定されている場合、`Issue/Issue-list.md` 内の該当Issueのステータスを `In Progress` に更新し、関連REQ列に `$req_number` を記入する。

### 5. 完了報告とPhase 1開始

以下を報告する。

```
## $req_number を開始しました（Phase 0 完了）

### 作成されたファイル
- inputs/$req_number/
- documents/$req_number/
- documents/$req_number/00_進捗管理.md

### 次のアクション：Phase 1（ヒアリング）
以下の質問に回答してください。

1. 何を実現したいですか？
2. なぜそれが必要ですか？（背景・目的）
3. 誰が使いますか？
4. いつまでに必要ですか？
5. 制約や前提条件はありますか？
6. 成功の基準は何ですか？
```
