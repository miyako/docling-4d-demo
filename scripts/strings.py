#!/usr/bin/env python3
"""The demo's user-visible strings, in one place.

`scripts/build_forms.py` replaces every matching English literal in a form with
`:xliff:<ID>`, and `scripts/build_localisation.py` writes the two XLIFF files
from the same dictionary, so a form can never reference an ID that has no
translation.

Engineering notes for the *content* of the strings, not the code: keep the
English and Japanese versions the same length within a few characters where the
string sits in a fixed-width object (card descriptions, verdict lines). A
translation that is half as long looks like a layout bug; the tight ones are
marked below.
"""

from __future__ import annotations

# key -> (english, japanese); every string referenced by a form or by
# Localized string in the code lives here exactly once.
STRINGS: dict[str, tuple[str, str]] = {
    # window titles (compared against the localised title in the Start reuse
    # loop, so both languages have to exist)
    "Window_Launcher": ("docling-4d demo", "docling-4d デモ"),
    "Window_Capabilities": ("docling-4d · capabilities", "docling-4d · 機能"),
    "Window_Convert": ("docling-4d · convert", "docling-4d · 変換"),
    "Window_Queue": ("docling-4d · queue", "docling-4d · キュー"),
    "Window_Errors": ("docling-4d · errors", "docling-4d · エラー"),

    # menus (the Common* items come from the 4D application's own .lproj)
    "MenuItemDemo": ("Demo", "デモ"),
    "MenuItemLauncher": ("Launcher", "ランチャー"),
    "MenuItemVersion": ("Component version", "コンポーネント版"),

    # launcher
    "App_Title": ("docling-4d", "docling-4d"),
    "Launcher_Sub": (
        "Offline document conversion inside 4D",
        "4D の中だけで動く文書変換",
    ),
    "Launcher_Hint": (
        "All conversions run locally. No file leaves the machine.",
        "変換はすべてローカルで実行されます。外部に送信しません。",
    ),
    "Card_Capabilities": ("Capabilities", "できること"),
    # No format count in the copy: the engine reports it live (225 at the time
    # of writing) and a hard-coded number goes stale on the next model update.
    "Card_Capabilities_Desc": (
        "Every common document format, plus OCR and table structure. Four outputs, read live from the engine.",
        "主要な文書形式に OCR と表構造。出力は4種類、すべてエンジンから直接読み取ります。",
    ),
    "Card_Convert": ("Convert", "変換"),
    "Card_Convert_Desc": (
        "Pick a sample, choose md / json / chunks / dclx, and read the result envelope the component returns.",
        "サンプルと出力形式を選び、コンポーネントが返す結果エンベロープをそのまま読みます。",
    ),
    "Card_Queue": ("Queue", "キュー"),
    "Card_Queue_Desc": (
        "Four jobs on one instance: FIFO scheduling, live status, cancellation, batch folder runs.",
        "1インスタンスに4ジョブ。順番実行、状態表示、キャンセル、フォルダ一括変換。",
    ),
    "Card_Errors": ("Errors", "エラー"),
    "Card_Errors_Desc": (
        "Nine ways to fail that are values, not exceptions: code, message, details, raw envelope.",
        "失敗は例外ではなく値。コード・メッセージ・詳細・生のエンベロープを9通りで確認します。",
    ),

    # shared
    "Common_Open": ("Open", "開く"),
    "Common_Close": ("Close", "閉じる"),
    "Common_Cancel": ("Cancel", "中止"),

    # capabilities
    "Caps_Title": ("What the engine can do", "エンジンにできること"),
    "Caps_Formats": ("Input formats", "入力形式"),
    "Caps_Outputs": ("Output formats", "出力形式"),
    "Caps_Features": ("Features", "機能"),
    "Caps_Upstream": ("Docling", "Docling 版"),
    "Caps_Filter": ("Filter by name", "名前で絞り込む"),
    "Caps_Excluded": ("Refused by policy", "受け付けない形式"),
    "Caps_Resources": ("Resources", "リソース"),
    "Caps_Open": ("Open a sample in Convert", "サンプルを変換画面で開く"),
    "Col_Format": ("Format", "形式"),
    "Col_Notes": ("Notes", "説明"),

    # convert
    "Convert_Title": ("Convert a document", "文書を変換する"),
    "Convert_Sample": ("Sample", "サンプル"),
    "Convert_To": ("Output format", "出力形式"),
    "Convert_Reuse": ("Reuse .dclx cache", ".dclx を再利用"),
    "Convert_Ocr": ("OCR", "OCR"),
    "Convert_Tables": ("Table structure", "表の構造"),
    "Convert_TextLayer": ("Text layer only", "テキスト層のみ"),
    "Convert_Pages": ("Pages", "ページ"),
    "Convert_PagesHint": ("1-2", "1-2"),
    "Convert_Chunker": ("Chunker", "分割方式"),
    "Convert_Tokens": ("Max tokens", "最大トークン"),
    "Col_Seq": ("#", "#"),
    "Col_Headings": ("Headings", "見出し"),
    "Col_Items": ("Items", "要素"),
    "Col_Text": ("Text", "本文"),
    "Tab_Markdown": ("Markdown", "Markdown"),
    "Tab_Json": ("JSON", "JSON"),
    "Tab_Chunks": ("Chunks", "チャンク"),
    "Tab_Envelope": ("Envelope", "エンベロープ"),

    # queue
    "Queue_Title": ("A queue of conversions", "変換キュー"),
    "Queue_Fill": ("Queue 4 jobs", "4ジョブ投入"),
    "Queue_Cancel": ("Cancel selected", "選択を中止"),
    "Queue_Batch": ("convertBatch folder", "フォルダ一括変換"),
    "Queue_Log": ("Log", "ログ"),
    "Col_Source": ("Source", "入力"),
    "Col_To": ("To", "出力"),
    "Col_Status": ("Status", "状態"),
    "Col_Ms": ("ms", "ミリ秒"),
    "Col_Note": ("Note", "備考"),

    # errors
    "Errors_Title": ("Failure is a value", "失敗は値である"),
    "Errors_Run": ("Run selected case", "選択したケースを実行"),
    "Col_Case": ("Case", "ケース"),
    "Col_Expected": ("Expected code", "期待するコード"),
}

# English text -> key, for the form generator. Identical English strings share
# one key on purpose: "Open" on four cards is the same word for a translator.
BY_TEXT: dict[str, str] = {}
for _key, (_en, _ja) in STRINGS.items():
    BY_TEXT.setdefault(_en, _key)


def key_for(text: str) -> str | None:
    return BY_TEXT.get(text)


def english(key: str) -> str:
    return STRINGS[key][0]


def japanese(key: str) -> str:
    return STRINGS[key][1]
