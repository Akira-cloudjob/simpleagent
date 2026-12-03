"""
共通ユーティリティ配置場所

このフォルダには、汎用的なユーティリティ関数を配置します。

配置例:
    - ファイル操作 (file_utils.py)
    - 日付処理 (date_utils.py)
    - 文字列処理 (string_utils.py)
    - ログ出力 (logger.py)
    - 環境変数 (env.py)

使い方:
    案件フォルダからインポート:

    ```python
    import sys
    from pathlib import Path
    sys.path.insert(0, str(Path(__file__).parent.parent))

    from utils.file_utils import read_json, write_json
    from utils.date_utils import format_date
    ```

注意:
    - このファイルは削除して、実際のモジュールを作成してください
    - ドメイン固有のロジックは common/ に配置してください
"""
