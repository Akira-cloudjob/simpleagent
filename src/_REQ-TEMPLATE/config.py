"""
設定ファイル - REQ-YYYY-NNN

このファイルにプロジェクト固有の設定を集約します。
"""

CONFIG = {
    # プロジェクト情報
    "project_name": "REQ-YYYY-NNN",
    "version": "1.0.0",

    # パス設定
    "input_dir": "./input",
    "output_dir": "./output",

    # 動作設定
    "debug": False,
    "timeout": 30,

    # TODO: プロジェクト固有の設定を追加
}

# セレクタ設定（UI自動化の場合）
SELECTORS = {
    # "button_submit": "#submit-btn",
    # "input_name": "input[name='username']",
}

# API設定（API連携の場合）
API_CONFIG = {
    # "base_url": "https://api.example.com",
    # "timeout": 30,
}
