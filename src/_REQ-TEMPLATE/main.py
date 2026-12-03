"""
メインエントリーポイント - REQ-YYYY-NNN

使い方:
    python main.py [オプション]

概要:
    このスクリプトは[目的]を実行します。
"""

import sys
from pathlib import Path

# 共通部品のインポート例
# sys.path.insert(0, str(Path(__file__).parent.parent))
# from common.module import SomeClass
# from utils.helper import some_function

from config import CONFIG


def main():
    """メイン処理"""
    print(f"プロジェクト: {CONFIG['project_name']}")

    # TODO: メイン処理を実装

    print("完了")


if __name__ == "__main__":
    main()
