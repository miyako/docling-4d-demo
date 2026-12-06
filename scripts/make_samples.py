#!/usr/bin/env python3
"""Regenerate the sample documents shipped under Resources/samples.

Every input format the docling-4d demo offers is produced here, so the
samples can be rebuilt from one place:

    python3 scripts/make_samples.py

Requires python-docx, openpyxl and Pillow (bundled with the agent runtime),
plus Google Chrome (HTML -> PDF) and the macOS `say` / `afconvert` tools for
the audio sample.
"""

from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "Resources" / "samples"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"


# --------------------------------------------------------------------------
# PDF (HTML -> PDF through headless Chrome)
# --------------------------------------------------------------------------

REPORT_EN = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>Quarterly Logistics Report</title>
<style>
 @page { size: A4; margin: 18mm 16mm; }
 body { font-family: "Helvetica Neue", Helvetica, Arial, sans-serif; font-size: 11pt;
        line-height: 1.45; color: #1d1d1f; }
 h1 { font-size: 20pt; margin: 0 0 2mm; }
 .sub { color: #6e6e73; margin: 0 0 8mm; }
 h2 { font-size: 13pt; margin: 7mm 0 2mm; border-bottom: 1px solid #d2d2d7; padding-bottom: 1mm; }
 table { border-collapse: collapse; width: 100%; margin: 3mm 0; font-size: 10pt; }
 th, td { border: 1px solid #c7c7cc; padding: 2mm 3mm; text-align: left; }
 th { background: #f5f5f7; }
 td.n { text-align: right; }
 .note { color: #6e6e73; font-size: 9pt; }
</style></head><body>
<h1>Quarterly Logistics Report &mdash; Q4 2026</h1>
<p class="sub">Northwind Freight &middot; Operations planning &middot; internal distribution</p>

<h2>1. Summary</h2>
<p>Shipment volume grew 8.4% against the previous quarter while the on-time
rate held at 94.1%. The Kanto hub absorbed most of the growth after the new
cross-dock lane opened in October. Two exceptions remain open: the Sapporo
lane lost half a day to weather on 14 November, and the Osaka returns desk is
still clearing a backlog created by the barcode reader replacement.</p>

<h2>2. Shipment volumes</h2>
<table>
 <tr><th>Region</th><th>Shipments</th><th>On-time %</th><th>Average days</th></tr>
 <tr><td>Hokkaido</td><td class="n">1,842</td><td class="n">91.2</td><td class="n">2.4</td></tr>
 <tr><td>Tohoku</td><td class="n">2,105</td><td class="n">93.8</td><td class="n">1.9</td></tr>
 <tr><td>Kanto</td><td class="n">7,431</td><td class="n">95.6</td><td class="n">1.1</td></tr>
 <tr><td>Chubu</td><td class="n">3,988</td><td class="n">94.3</td><td class="n">1.6</td></tr>
 <tr><td>Kansai</td><td class="n">4,217</td><td class="n">92.9</td><td class="n">1.8</td></tr>
 <tr><td>Kyushu</td><td class="n">2,566</td><td class="n">93.1</td><td class="n">2.1</td></tr>
 <tr><td><strong>Total</strong></td><td class="n"><strong>22,149</strong></td><td class="n"><strong>94.1</strong></td><td class="n"><strong>1.5</strong></td></tr>
</table>
<p class="note">Figures cover parcels and pallets handled in the quarter, excluding returns.</p>

<h2>3. Exceptions</h2>
<ul>
 <li>Sapporo lane: 6 hour delay on 14 November, weather related, no customer claim.</li>
 <li>Osaka returns desk: 312 items awaiting re-barcode, expected clear by 20 December.</li>
 <li>Chubu night shuttle: two missed departures, root cause under review.</li>
</ul>

<h2>4. Outlook</h2>
<p>January volume is projected at 24,000 shipments, an 8% increase. The Kanto
hub is assumed to carry the additional load without a second shift until
February. Capital requests for the returns desk automation are separate.</p>

<h2>5. Methodology</h2>
<p>Volumes are counted at the first scan after consolidation. On-time means
delivered within the customer contract window, measured to the hour. Average
days are calendar days from pickup scan to delivery scan.</p>
</body></html>
"""

REPORT_JA = """<!DOCTYPE html>
<html lang="ja"><head><meta charset="utf-8"><title>四半期物流レポート</title>
<style>
 @page { size: A4; margin: 18mm 16mm; }
 body { font-family: "Hiragino Sans", "Yu Gothic", sans-serif; font-size: 11pt;
        line-height: 1.7; color: #1d1d1f; }
 h1 { font-size: 19pt; margin: 0 0 2mm; }
 .sub { color: #6e6e73; margin: 0 0 8mm; }
 h2 { font-size: 13pt; margin: 7mm 0 2mm; border-bottom: 1px solid #d2d2d7; padding-bottom: 1mm; }
 table { border-collapse: collapse; width: 100%; margin: 3mm 0; font-size: 10pt; }
 th, td { border: 1px solid #c7c7cc; padding: 2mm 3mm; text-align: left; }
 th { background: #f5f5f7; }
 td.n { text-align: right; }
 .note { color: #6e6e73; font-size: 9pt; }
</style></head><body>
<h1>四半期物流レポート 2026年度 第4四半期</h1>
<p class="sub">ノースウィンド運輸 ・ オペレーション企画部 ・ 社内配布資料</p>

<h2>1. 概要</h2>
<p>出荷件数は前四半期比で 8.4% 増加し、定時率は 94.1% を維持しました。10月に
新設したクロスドックレーンにより、関東ハブが増加分の大半を吸収しています。
未解決の事象は 2 件です。11月14日の札幌便は悪天候により半日遅延し、大阪の
返品窓口ではバーコードリーダー更新に伴う滞留を解消中です。</p>

<h2>2. 出荷実績</h2>
<table>
 <tr><th>地域</th><th>出荷件数</th><th>定時率（%）</th><th>平均日数</th></tr>
 <tr><td>北海道</td><td class="n">1,842</td><td class="n">91.2</td><td class="n">2.4</td></tr>
 <tr><td>東北</td><td class="n">2,105</td><td class="n">93.8</td><td class="n">1.9</td></tr>
 <tr><td>関東</td><td class="n">7,431</td><td class="n">95.6</td><td class="n">1.1</td></tr>
 <tr><td>中部</td><td class="n">3,988</td><td class="n">94.3</td><td class="n">1.6</td></tr>
 <tr><td>近畿</td><td class="n">4,217</td><td class="n">92.9</td><td class="n">1.8</td></tr>
 <tr><td>九州</td><td class="n">2,566</td><td class="n">93.1</td><td class="n">2.1</td></tr>
 <tr><td><strong>合計</strong></td><td class="n"><strong>22,149</strong></td><td class="n"><strong>94.1</strong></td><td class="n"><strong>1.5</strong></td></tr>
</table>
<p class="note">数値は当四半期に取り扱った宅配便とパレットの合計で、返品は含みません。</p>

<h2>3. 未解決事項</h2>
<ul>
 <li>札幌便：11月14日に6時間の遅延。悪天候によるもので、顧客からの請求はありません。</li>
 <li>大阪返品窓口：バーコード再貼付待ちが312件。12月20日までの解消を見込んでいます。</li>
 <li>中部ナイトシャトル：出発便の欠航が2件。原因を調査中です。</li>
</ul>

<h2>4. 見通し</h2>
<p>1月の出荷件数は 24,000 件（前年同月比 8% 増）を見込んでいます。関東ハブは
2月まで2交代制とせずに増加分を処理できる前提です。返品窓口の自動化に関する
投資申請は別途行います。</p>
</body></html>
"""


def pdf_from_html(html: str, name: str) -> None:
    if not Path(CHROME).exists():
        sys.exit(f"Chrome not found: {CHROME}")
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp) / f"{name}.html"
        src.write_text(html, encoding="utf-8")
        subprocess.run(
            [
                CHROME,
                "--headless",
                "--disable-gpu",
                "--no-pdf-header-footer",
                f"--print-to-pdf={OUT / (name + '.pdf')}",
                src.as_uri(),
            ],
            check=True,
            capture_output=True,
        )


# --------------------------------------------------------------------------
# DOCX / XLSX / HTML / MD / PNG / WAV
# --------------------------------------------------------------------------


def make_docx() -> None:
    from docx import Document

    doc = Document()
    doc.add_heading("Field Sensor FS-200", level=0)
    doc.add_paragraph("Product specification · revision 3 · Hardware engineering")

    doc.add_heading("Overview", level=1)
    doc.add_paragraph(
        "The FS-200 is a battery powered environmental sensor for warehouse and "
        "cold-chain deployments. It reports temperature, humidity and shock events "
        "over LoRaWAN and stores 90 days of readings locally."
    )

    doc.add_heading("Electrical", level=1)
    for item in (
        "Supply: 3.6 V lithium thionyl chloride, 2 cells in series.",
        "Battery life: 5 years at one report per 15 minutes.",
        "Sleep current: 4 µA typical, 9 µA maximum at 25 °C.",
    ):
        doc.add_paragraph(item, style="List Bullet")

    doc.add_heading("Specifications", level=1)
    table = doc.add_table(rows=1, cols=3)
    table.style = "Table Grid"
    head = table.rows[0].cells
    head[0].text, head[1].text, head[2].text = "Parameter", "Range", "Accuracy"
    for param, rng, acc in (
        ("Temperature", "-40 to 85 °C", "±0.3 °C"),
        ("Humidity", "0 to 100 %RH", "±2 %RH"),
        ("Shock", "up to 16 g", "±5 %"),
        ("Storage", "32 MB", "90 days at 15 min"),
    ):
        row = table.add_row().cells
        row[0].text, row[1].text, row[2].text = param, rng, acc

    doc.add_heading("Open questions", level=1)
    doc.add_paragraph(
        "The enclosure seal must be re-qualified after the vendor change.", style="List Bullet"
    )
    doc.add_paragraph("Radio certification for the 923 MHz band is pending.", style="List Bullet")

    doc.save(OUT / "spec.docx")


def make_xlsx() -> None:
    from openpyxl import Workbook
    from openpyxl.styles import Font

    wb = Workbook()
    ws = wb.active
    ws.title = "Q4"
    rows = [
        ["Product", "Units", "Unit price", "Revenue"],
        ["FS-200 sensor", 1240, 18000, 22320000],
        ["FS-200 mounting kit", 610, 2400, 1464000],
        ["GW-1 gateway", 84, 96000, 8064000],
        ["Spare battery pack", 430, 3600, 1548000],
        ["Commissioning service", 52, 42000, 2184000],
    ]
    for row in rows:
        ws.append(row)
    ws.append(["Total", "", "", "=SUM(D2:D6)"])
    for cell in ws[1]:
        cell.font = Font(bold=True)
    for cell in ws["D"][1:]:
        cell.number_format = "#,##0"
    for row in ws.iter_rows(min_row=2, max_row=6):
        row[1].number_format = "#,##0"
    ws["A7"].font = Font(bold=True)
    ws["D7"].font = Font(bold=True)
    wb.save(OUT / "sales.xlsx")


PAGE_HTML = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>Docling offline</title></head>
<body>
<h1>Docling runs offline</h1>
<p>The engine, the ONNX models, the tokenizer and the fonts ship inside the
component. Nothing is downloaded when a document is converted.</p>
<h2>What the adapter clears</h2>
<ul>
  <li>inherited <code>DOCLING_*</code> and <code>ORT_*</code> variables</li>
  <li>ONNX Runtime telemetry</li>
</ul>
<h2>Reported limits</h2>
<table>
  <tr><th>Item</th><th>Value</th></tr>
  <tr><td>Protocol</td><td>v1</td></tr>
  <tr><td>Engine</td><td>docling.rs 2.94.2</td></tr>
  <tr><td>Models</td><td>923 MB, 71 files</td></tr>
</table>
</body></html>
"""

NOTES_MD = """# Notes on docling-4d

The component wraps the `docling` adapter, which runs the bundled
`docling-rs` engine with a fixed argument list.

## Output formats

| Format | `output:"value"` | `output:"file"` |
|---|---|---|
| `md` | Text | 4D.File |
| `json` | Object | 4D.File |
| `chunks` | Object | 4D.File |
| `dclx` | 4D.Blob | 4D.File |

## Why DCLX matters

A `.dclx` archive keeps the parsed document, so a second conversion skips
layout and OCR:

1. convert the PDF to DCLX once (slow);
2. convert the DCLX to Markdown, JSON or chunks (fast).

```4d
$result:=$docling.convertFile($file; New object("to"; "dclx"; "destination"; $dest))
```

> DCLX round trips are not promised to be byte-identical to a direct conversion.
"""


def make_markdown() -> None:
    (OUT / "notes.md").write_text(NOTES_MD, encoding="utf-8")


def make_html() -> None:
    (OUT / "page.html").write_text(PAGE_HTML, encoding="utf-8")


def make_png() -> None:
    from PIL import Image, ImageDraw, ImageFont

    width, height = 1240, 780
    image = Image.new("RGB", (width, height), "white")
    draw = ImageDraw.Draw(image)

    def font(size: int):
        for candidate in (
            "/System/Library/Fonts/Supplemental/Arial.ttf",
            "/System/Library/Fonts/Helvetica.ttc",
        ):
            if Path(candidate).exists():
                return ImageFont.truetype(candidate, size)
        return ImageFont.load_default()

    draw.text((70, 60), "PURCHASE ORDER", font=font(46), fill="#111111")
    draw.text((70, 130), "PO-2026-1184", font=font(30), fill="#333333")
    lines = [
        "Supplier        Acme Industrial Supply",
        "Deliver to      Northwind Freight, Kanto Hub, Dock 4",
        "Ordered         2026-11-28",
        "",
        "FS-200 sensor                 x 120     JPY 2,160,000",
        "GW-1 gateway                  x   8     JPY   768,000",
        "Mounting kit                  x  60     JPY   144,000",
        "",
        "Total                                   JPY 3,072,000",
    ]
    y = 220
    for line in lines:
        draw.text((70, y), line, font=font(27), fill="#1d1d1f")
        y += 52
    draw.line([(70, y + 10), (1170, y + 10)], fill="#999999", width=2)
    draw.text((70, y + 30), "Authorised by: K. Miyako", font=font(24), fill="#555555")

    image.save(OUT / "scan_en.png", "PNG")


def make_wav() -> None:
    if not shutil.which("say") or not shutil.which("afconvert"):
        print("say/afconvert not available; skipping the audio sample", file=sys.stderr)
        return
    sentence = (
        "Docling converts documents on the local machine. "
        "The engine, the models and the fonts all ship inside the component, "
        "so no network access is required."
    )
    with tempfile.TemporaryDirectory() as tmp:
        aiff = Path(tmp) / "speech.aiff"
        subprocess.run(["say", "-v", "Samantha", "-o", str(aiff), sentence], check=True)
        subprocess.run(
            ["afconvert", "-f", "WAVE", "-d", "LEI16@16000", str(aiff), str(OUT / "speech_en.wav")],
            check=True,
        )


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    pdf_from_html(REPORT_EN, "report_en")
    pdf_from_html(REPORT_JA, "report_ja")
    make_docx()
    make_xlsx()
    make_html()
    make_markdown()
    make_png()
    make_wav()
    for item in sorted(OUT.iterdir()):
        print(f"{item.name:20s} {item.stat().st_size:>10,d} bytes")


if __name__ == "__main__":
    main()
