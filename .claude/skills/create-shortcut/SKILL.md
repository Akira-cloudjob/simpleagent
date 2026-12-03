---
name: create-shortcut
description: >
  デスクトップに「指定フォルダを Cursor で開く」ショートカット（.command ファイル）を作成する。
  Cursor.app は /Applications/Cursor.app を前提とし、存在しない場合はユーザーにパスを確認する。
  ショートカット名はフォルダ名と同じにする。
  「Cursorのショートカット作って」「デスクトップにショートカット」等の依頼時に使用。
allowed-tools:
  - Bash(open:*)
  - Bash(chmod:*)
  - Bash(ls:*)
  - Bash(test:*)
  - AskUserQuestion
---

# デスクトップ ショートカット作成 Skill（macOS）

## 概要

指定したプロジェクトフォルダを **Cursor で開くショートカット** をデスクトップに作成する。
複数プロジェクトを素早く開けるようにするのが目的。

macOS には Windows の `.lnk` に相当するものが無いため、**実行可能な `.command` ファイル**を
作成する（Finder からダブルクリックで起動できる）。

## 前提: Cursor.app のパス

標準インストール先を前提とする:

```
/Applications/Cursor.app
```

このパスに Cursor.app が **存在しない場合は、必ずユーザーに正しいパスを確認する**
（勝手に別パスを推測して作成しない）。

> ⚠️ **動作未確認**: 2026-09-06 時点で本スキルの検証環境に Cursor は未導入のため、
> macOS 上での動作は確認できていない。初回利用時に起動を確認すること。

## 使い方

```
/create-shortcut                    # カレントプロジェクトを対象
/create-shortcut ~/agents/xxx       # フォルダを明示指定
```

- 引数なし → 現在の作業プロジェクトフォルダを対象にする
- 引数あり → 指定フォルダを対象にする

## 手順

### 1. 対象フォルダの決定

- 引数があればそのフォルダ、なければカレントプロジェクトのルートを対象にする。
- **ショートカット名 = フォルダ名**（`basename`）とする。

### 2. Cursor.app の存在確認

```bash
test -d "/Applications/Cursor.app" && echo "FOUND" || echo "NOT_FOUND"
```

- **存在する** → そのパスを使って手順3へ。
- **存在しない** → `AskUserQuestion` でユーザーに Cursor.app のフルパスを確認する。
  推測で別の場所を探して勝手に採用しない。

### 3. ショートカット作成（.command ファイル）

`$TARGET_DIR` と `$CURSOR_APP` を置換して実行する。

```bash
CURSOR_APP="/Applications/Cursor.app"          # 手順2で確定したパス
PROJECT="$TARGET_DIR"                          # 手順1で決定した対象フォルダ

NAME=$(basename "$PROJECT")
SHORTCUT="$HOME/Desktop/$NAME.command"

cat > "$SHORTCUT" <<EOF
#!/bin/bash
# Open $NAME in Cursor
open -a "$CURSOR_APP" "$PROJECT"
EOF

chmod +x "$SHORTCUT"

echo "Created: $SHORTCUT"
test -x "$SHORTCUT" && echo "Exists : yes" || echo "Exists : no"
```

### 4. 完了報告

作成した `.command` のパスとショートカット名（=フォルダ名）を1行で伝える。

## 注意

- **名前はフォルダ名と一致**させる（拡張子 `.command` を除いた表示名がフォルダ名）。
- **フォルダは `open -a` の引数で渡す**。アプリ本体のパスを対象フォルダに置き換えない
  （Cursor を起動しつつフォルダを開かせるため）。
- 同名 `.command` が既にある場合は上書きされる。別名にしたいときはユーザーに確認する。
- パスに空白が含まれてもよいよう、変数は必ずダブルクォートで囲む。
- `chmod +x` を忘れるとダブルクリックで起動しない（テキストエディタで開いてしまう）。
- 初回実行時は Gatekeeper の確認ダイアログが出ることがある。その場合は
  「システム設定 → プライバシーとセキュリティ」から許可する。
- ダブルクリック時に Terminal ウィンドウが残るのが気になる場合は、
  Terminal の環境設定「シェルの終了時」を「ウィンドウを閉じる」に設定する。
- Cursor.app パスが前提と違う場合は **必ずユーザー確認**（推測禁止）。
