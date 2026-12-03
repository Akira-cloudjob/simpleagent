---
name: cursor-edit-setting
description: >
  VSCode/Cursorのウィンドウ色（タイトルバー・アクティビティバー・ステータスバー）を
  指定色に変更する。引数に「赤」「青」などの色合いを渡すと、対応するカラーパレットで
  .vscode/settings.json を作成/更新する。プロジェクトの見分けを付けたいときに使用。
  「色を変えて」「ウィンドウを○色に」「タイトルバーの色」「Cursorの色」等の依頼時に使用。
allowed-tools:
  - Read
  - Write
  - Edit
---

# Cursor/VSCode ウィンドウ色変更 Skill

## 概要

`.vscode/settings.json` の `workbench.colorCustomizations` を編集し、
**タイトルバー・アクティビティバー・ステータスバー**を指定色に統一する。
複数プロジェクトを同時に開くとき、色でウィンドウを見分けやすくするのが目的。

## 使い方

```
/cursor-edit-setting 青
/cursor-edit-setting red
/cursor-edit-setting 緑
```

引数に色合い（日本語 or 英語）を指定する。引数が省略された場合は、
何色にするかユーザーに確認する。

## 手順

1. **引数の色を解釈** → 下記カラーパレット表から `activeBackground` と `foreground` を決定
   - 表にない色名は、最も近い色を選ぶ（例: 「水色」→ シアン系、「ワイン」→ 赤系）
2. **既存ファイル確認** → `.vscode/settings.json` を Read
   - 存在する場合: `workbench.colorCustomizations` のみを Edit で差し替え、他の設定は保持
   - 存在しない場合: `.vscode/` ごと新規に Write
3. **書き込み内容**（`COLOR` と `FG` を置換）:

```json
{
  "workbench.colorCustomizations": {
    "titleBar.activeBackground": "COLOR",
    "titleBar.activeForeground": "FG",
    "titleBar.inactiveBackground": "COLOR",
    "activityBar.background": "COLOR",
    "statusBar.background": "COLOR",
    "statusBar.foreground": "FG"
  }
}
```

4. **完了報告** → 適用した色名・HEXコードを1行で伝える

## カラーパレット表

落ち着いた濃色を採用（バーの背景として視認性が高く、白文字が映える）。

| 色名（引数例） | activeBackground | foreground | イメージ |
|---|---|---|---|
| 赤 / red | `#7b2d2d` | `#ffffff` | ワインレッド |
| 青 / blue | `#2d4a7b` | `#ffffff` | ネイビー（デフォルト） |
| 緑 / green | `#2d7b4a` | `#ffffff` | フォレストグリーン |
| 紫 / purple | `#5a2d7b` | `#ffffff` | パープル |
| 橙 / orange | `#a35a1e` | `#ffffff` | オレンジブラウン |
| 桃 / pink | `#a3306e` | `#ffffff` | マゼンタピンク |
| 黄 / yellow | `#8a7a1e` | `#ffffff` | マスタード |
| 水色 / cyan | `#1e6e7b` | `#ffffff` | ティール |
| 灰 / gray | `#44474d` | `#ffffff` | グレー |
| 茶 / brown | `#5c4433` | `#ffffff` | ブラウン |
| 黒 / black | `#1e1e2d` | `#ffffff` | ダークネイビー |

### 明るい色を指定された場合

「明るい黄」「ライトグリーン」等、明度の高い背景を明示的に求められたときは
`foreground` を `#000000`（黒文字）にして視認性を確保する。

## 注意

- **他の設定を壊さない**: 既存の `.vscode/settings.json` に他キーがある場合は
  `workbench.colorCustomizations` のみ置換すること（全体上書き禁止）。
- **カレントプロジェクト対象**: 特に指定がなければ、作業中プロジェクトの
  `.vscode/settings.json` を対象とする。
- inactive系は active と同色にして、フォーカスの有無に関わらず色を維持する。
