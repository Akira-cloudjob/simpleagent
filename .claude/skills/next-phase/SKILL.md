---
description: >
  現在のPhaseを承認し次のPhaseを開始する。必ずユーザーが明示的に呼び出す。
  「次へ」「承認」「Y」「NEXT」などの会話トリガーでは自動実行しない。
disable-model-invocation: true
argument-hint: REQ-YYYY-NNN
arguments: [req_number]
allowed-tools:
  - Read
  - Write
  - Bash(cat *)
  - Bash(ls *)
  - Bash(test *)
---

# /next-phase — フェーズ遷移

## 現在の進捗状態

!`cat documents/$req_number/00_進捗管理.md`

---

## 実行手順

REQ番号: **$req_number**

### 1. 現在Phaseの特定

上記の進捗状態から「🔄 進行中」のPhaseを特定する。

### 2. 成果物チェック

現在Phaseの必須成果物が存在するか確認する。

| Phase | 必須成果物 | パス |
|-------|-----------|------|
| 1 | ヒアリング記録.md | `documents/$req_number/ヒアリング記録.md` |
| 2 | 要求定義書 | `documents/$req_number/01_要求定義書.md` |
| 3 | 設計書 | `documents/$req_number/02_設計書.md` |
| 4 | WBS | `documents/$req_number/03_WBS.md` |
| 5 | 実装物+README | `src/$req_number/README.md` |
| 6 | 完了報告書 | `documents/$req_number/04_完了報告.md` |
| 7 | Issue更新確認 | `Issue/Issue-list.md`（目視確認） |

成果物が存在しない場合は**中断**し、以下を報告する。

```
⚠️ Phase X の成果物が見つかりません。
不足ファイル: [パス]
先に成果物を作成してから /next-phase を実行してください。
```

### 3. 承認ファイルの確認（Phase 2・3・4・6 のみ）

承認が必要なPhaseでは `.claude/approvals/$req_number-phase-N-approved.txt` の存在を確認する。

存在しない場合は**中断**し、以下を報告する。

```
⚠️ Phase X の承認ファイルが見つかりません。
/approve-phase X を先に実行してください。
```

### 4. 00_進捗管理.md の更新

`documents/$req_number/00_進捗管理.md` を更新する。

- 現在Phase の状態: `🔄` → `✅`、承認日に本日の日付を記入
- 次Phase の状態: `⏳` → `🔄`
- ステータス欄: 「Phase N+1 進行中」に更新
- 作業ログ: フェーズ完了の記録を追記

### 5. 次Phase開始ガイダンス

#### Phase 1 → 2（ヒアリング完了 → 要求定義）

```
Phase 1（ヒアリング）完了。

次は Phase 2（要求定義）です。
WHAT（何を実現するか）を文書化してください。

作成先: documents/$req_number/01_要求定義書.md
テンプレート: templates/01_要求定義書.md

完了後、人間にレビューを依頼し /approve-phase 2 で承認を受けてから
/next-phase $req_number を実行してください。
```

#### Phase 2 → 3（要求定義 → 設計）

```
Phase 2（要求定義）承認済み。

次は Phase 3（設計）です。
HOW（どう実現するか）を文書化してください。

作成先: documents/$req_number/02_設計書.md
テンプレート: templates/02_設計書.md

完了後、人間にレビューを依頼し /approve-phase 3 で承認を受けてから
/next-phase $req_number を実行してください。
```

#### Phase 3 → 4（設計 → WBS）

```
Phase 3（設計）承認済み。

次は Phase 4（WBS）です。
タスク分解・工数見積・役割分担を文書化してください。

作成先: documents/$req_number/03_WBS.md
テンプレート: templates/03_WBS.md

完了後、人間と分担について合意し /approve-phase 4 で承認を受けてから
/next-phase $req_number を実行してください。
```

#### Phase 4 → 5（WBS → 実装）

```
Phase 4（WBS）承認済み。

次は Phase 5（実装）です。
WBSに従って実装を進めてください。

作成先: src/$req_number/
人間タスクは人間に依頼し、動作確認完了後に
/next-phase $req_number を実行してください。
```

#### Phase 5 → 6（実装 → 完了報告）

```
Phase 5（実装）完了。

次は Phase 6（完了報告）です。
成果物一覧・実行方法・WBS実績・教訓を文書化してください。

作成先: documents/$req_number/04_完了報告.md
教訓追記先: knowledge/lessons/

完了後、人間にレビューを依頼し /approve-phase 6 で承認を受けてから
/next-phase $req_number を実行してください。
```

#### Phase 6 → 7（完了報告 → Issue管理）

```
Phase 6（完了報告）承認済み。

次は Phase 7（Issue管理）です。
以下を実行してください。

1. Issue/Issue-list.md に今後の課題を起票
2. 優先度（P0-P3）を設定
3. P1 Issueを束ねて次REQ候補を提示
4. knowledge/lessons/ から knowledge/business/ へルール昇格

完了後、/next-phase $req_number を実行してください。
```

#### Phase 7 → REQ完了

```
Phase 7（Issue管理）完了。

$req_number はすべてのPhaseが完了しました。

## 完了サマリー
- REQ番号: $req_number
- 全Phase: ✅
- 成果物: src/$req_number/
- ナレッジ更新: knowledge/lessons/, knowledge/business/
```
