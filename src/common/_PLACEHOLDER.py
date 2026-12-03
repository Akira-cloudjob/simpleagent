"""
共通コンポーネント配置場所

このフォルダには、複数案件で再利用するコンポーネントを配置します。

配置例:
    - 認証モジュール (auth.py)
    - API クライアント (api_client.py)
    - データモデル (models.py)
    - 外部システム連携 (external_system.py)

使い方:
    案件フォルダからインポート:

    ```python
    import sys
    from pathlib import Path
    sys.path.insert(0, str(Path(__file__).parent.parent))

    from common.auth import Authenticator
    from common.api_client import APIClient
    ```

注意:
    - このファイルは削除して、実際のモジュールを作成してください
    - 案件固有のコードは src/REQ-YYYY-NNN/ に配置してください
"""
