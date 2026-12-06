#!/usr/bin/env python3
"""Generate the .4DForm sources of the docling-4d demo.

The forms are authored JSON, but five of them share the same card / header /
column geometry. Keeping that geometry in one place means a layout fix happens
once instead of five times, and the audits (form_layout_calc.py,
form_audit.py) keep passing after the tweak.

Run from the repository root:

    python3 scripts/build_forms.py

Writes Project/Sources/Forms/<Form>/form.4DForm.
"""

from __future__ import annotations

import json
import pathlib

from strings import key_for

ROOT = pathlib.Path(__file__).resolve().parent.parent
FORMS = ROOT / "Project" / "Sources" / "Forms"

INK = "#102A43"
INK_SOFT = "#334E68"
MUTED = "#627D98"
LINE = "#D9E2EC"
CARD = "#F0F4F8"
WHITE = "#FFFFFF"
BAND_SUB = "#9FB3C8"
ACCENT = "#0B7285"
MENU_BAR = "Menu Bar #1"

PAGE_BG = "#FFFFFF"


# --------------------------------------------------------------------------
# object helpers
# --------------------------------------------------------------------------


def text(name, left, top, width, height, value, size=12, bold=False,
         color=INK_SOFT, align=None, fill=None, radius=None):
    o = {
        "type": "text",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "text": value,
        "fontSize": size,
        "stroke": color,
    }
    if bold:
        o["fontWeight"] = "bold"
    if align:
        o["textAlign"] = align
    if fill:
        o["fill"] = fill
    if radius is not None:
        o["borderRadius"] = radius
    return (name, o)


def label(name, left, top, width, height, expr, size=12, bold=False,
          color=INK_SOFT, mono=False, align=None, multiline=False):
    """A non-enterable input used as a dynamic label.

    A static text object ignores dataSource, so every value that changes has
    to be an input. `fill: transparent` + `borderStyle: none` keeps it looking
    like a label, and the explicit fill also keeps form_audit.py happy.
    """
    o = {
        "type": "input",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "dataSource": expr,
        "dataSourceTypeHint": "text",
        "enterable": False,
        "focusable": False,
        "borderStyle": "none",
        "fill": "transparent",
        "fontSize": size,
        "stroke": color,
        "multiline": "yes" if multiline else "no",
    }
    if multiline:
        o["wordwrap"] = "automatic"
        o["scrollbarVertical"] = "automatic"
    if bold:
        o["fontWeight"] = "bold"
    if mono:
        o["fontFamily"] = "Menlo"
    if align:
        o["textAlign"] = align
    return (name, o)


def field(name, left, top, width, height, expr, value_type="text",
          placeholder=None, mono=False, multiline=False, method=None,
          events=None):
    o = {
        "type": "input",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "dataSource": expr,
        "dataSourceTypeHint": value_type,
        "borderStyle": "solid",
        "borderRadius": 6,
        "fill": WHITE,
        "fontSize": 12,
        "multiline": "yes" if multiline else "no",
    }
    if multiline:
        o["wordwrap"] = "automatic"
        o["scrollbarVertical"] = "automatic"
    if placeholder:
        o["placeholder"] = placeholder
    if mono:
        o["fontFamily"] = "Menlo"
        o["fontSize"] = 11
    if method:
        o["method"] = f"ObjectMethods/{method}.4dm"
        o["events"] = events or ["onDataChange"]
    return (name, o)


def button(name, left, top, width, height, title, method, default=False):
    o = {
        "type": "button",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "text": title,
        "style": "regular",
        "method": f"ObjectMethods/{method}.4dm",
        "events": ["onClick"],
    }
    if default:
        o["defaultButton"] = True
    return (name, o)


def action_button(name, left, top, width, height, title, action):
    return (name, {
        "type": "button",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "text": title,
        "style": "regular",
        "action": action,
    })


def checkbox(name, left, top, width, height, expr, title):
    return (name, {
        "type": "checkbox",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "text": title,
        "dataSource": expr,
        "dataSourceTypeHint": "boolean",
        "fontSize": 12,
        "stroke": INK_SOFT,
    })


def dropdown(name, left, top, width, height, expr, choices,
             value_type="text", method=None):
    o = {
        "type": "dropdown",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "dataSource": expr,
        "dataSourceTypeHint": value_type,
        "choiceList": choices,
        "saveAs": "reference" if value_type == "integer" else "value",
        "fontSize": 12,
    }
    if method:
        o["method"] = f"ObjectMethods/{method}.4dm"
        o["events"] = ["onDataChange"]
    return (name, o)


def rect(name, left, top, width, height, fill, radius=0, stroke=None):
    o = {
        "type": "rectangle",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "fill": fill,
    }
    if radius:
        o["borderRadius"] = radius
    if stroke:
        o["borderStyle"] = "solid"
        o["stroke"] = stroke
    return (name, o)


def tab(name, left, top, width, height, labels):
    return (name, {
        "type": "tab",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "labels": labels,
        "action": "gotoPage",
        "fontSize": 12,
    })


def listbox(name, left, top, width, height, expr, columns,
            selection="single", method=None, events=None, current=None):
    """columns: list of (name, title, dataSource, width, minWidth)."""
    cols = []
    for cname, title, source, col_width, minwidth in columns:
        col = {
            "name": cname,
            "dataSource": source,
            "width": col_width,
            "minWidth": minwidth,
            "truncateMode": "none",
            "header": {"name": cname + "Header", "text": title,
                       "truncateMode": "none"},
        }
        cols.append(col)
    o = {
        "type": "listbox",
        "left": left,
        "top": top,
        "width": width,
        "height": height,
        "dataSource": expr,
        "dataSourceTypeHint": "collection",
        "listboxType": "collection",
        "resizingMode": "legacy",
        "selectionMode": selection,
        "scrollbarVertical": "automatic",
        "columns": cols,
        "fontSize": 12,
        "stroke": INK_SOFT,
        "fill": WHITE,
    }
    if method:
        o["method"] = f"ObjectMethods/{method}.4dm"
        o["events"] = events or ["onSelectionChange"]
    if current:
        o["currentItemSource"] = current
    return (name, o)


def header(title, subtitle, width, height=72, title_size=18):
    objs = [
        rect("band", 0, 0, width, height, INK),
        text("bandTitle", 24, 16 if height > 70 else 12, width - 48, 26,
             title, title_size, bold=True, color=WHITE),
        label("bandSub", 26, 44 if height > 70 else 38, width - 260, 18,
              "Form.headline", size=12, color=BAND_SUB),
    ]
    return objs


def card(x, y, w, h, title, desc, method, gap=18):
    return [
        rect("cardBg", x, y, w, h, CARD, radius=10, stroke=LINE),
        text("cardTitle", x + gap, y + 16, w - 2 * gap, 22, title, 15,
             bold=True, color=INK),
        text("cardDesc", x + gap, y + 44, w - 2 * gap, h - 96, desc, 12,
             color=MUTED),
        button("cardOpen", x + gap, y + h - 42, w - 2 * gap, 28, "Open",
               method),
    ]


def unique(objects):
    """Prefix duplicate names created by the card helper (4D needs unique)."""
    seen = {}
    out = {}
    for name, obj in objects:
        if name in seen:
            seen[name] += 1
            name = f"{name}{seen[name]}"
        else:
            seen[name] = 1
        out[name] = obj
    return out


def form(name, width, height, objects_pages, method=True, sizing=("fixed", "fixed"),
         title="", min_width=None, min_height=None):
    data = {
        "$4d": {"version": "1", "kind": "form"},
        "name": name,
        "windowTitle": title or name,
        "windowSizingX": sizing[0],
        "windowSizingY": sizing[1],
        "windowMinWidth": min_width or width,
        "windowMinHeight": min_height or height,
        "windowMaxWidth": width if sizing[0] == "fixed" else 32767,
        "windowMaxHeight": height if sizing[1] == "fixed" else 32767,
        "rightMargin": 0,
        "bottomMargin": 0,
        "colorScheme": "light",
        "menuBar": MENU_BAR,
        "events": ["onLoad", "onUnload"] if method else [],
        "destination": "detailScreen",
        "pages": [],
    }
    if method:
        data["method"] = "method.4dm"
    for page in objects_pages:
        data["pages"].append({"objects": unique(page)})
    return data


XL_TITLE_KEYS = ("text", "title", "placeholder", "windowTitle")


def localise(node):
    """Replace English literals with ':xliff:<ID>' references.

    Only whole values are replaced: 4D resolves ':xliff:' in static JSON
    properties and nowhere else, and a placeholder takes an ID only as its
    entire value. Anything built in code uses Localized string instead.
    """
    if isinstance(node, dict):
        for key, value in list(node.items()):
            if key in XL_TITLE_KEYS and isinstance(value, str):
                found = key_for(value)
                if found:
                    node[key] = ":xliff:" + found
            elif key == "labels" and isinstance(value, list):
                node[key] = [
                    ":xliff:" + key_for(item) if key_for(item) else item
                    for item in value
                ]
            else:
                localise(value)
    elif isinstance(node, list):
        for item in node:
            localise(item)


def write(name, data):
    localise(data)
    d = FORMS / name
    d.mkdir(parents=True, exist_ok=True)
    path = d / "form.4DForm"
    path.write_text(json.dumps(data, indent="\t", ensure_ascii=False) + "\n",
                    encoding="utf-8")
    print(f"wrote {path.relative_to(ROOT)}")


# --------------------------------------------------------------------------
# samples mirror Demo_Samples (project method, single source of truth is the
# method -- these lists must stay in sync; Demo_SelfTest checks the files)
# --------------------------------------------------------------------------

SAMPLE_FILES = [
    "report_en.pdf",
    "report_ja.pdf",
    "scan_en.png",
    "spec.docx",
    "sales.xlsx",
    "page.html",
    "notes.md",
]


# --------------------------------------------------------------------------
# Demo_Launcher
# --------------------------------------------------------------------------

def build_launcher():
    W, H = 800, 528
    page0 = [rect("pageBg", 0, 0, W, H, PAGE_BG)]
    page1 = header("docling-4d", "", W, height=112, title_size=26)
    page1[1] = text("bandTitle", 32, 28, 460, 34, "docling-4d", 26,
                    bold=True, color=WHITE)
    page1[2] = text("bandSub", 34, 66, 470, 18,
                    "Offline document conversion inside 4D",
                    13, color=BAND_SUB)
    page1.append(dropdown("langPicker", 664, 34, 104, 26, "Form.lang",
                          ["English", "日本語"], value_type="integer",
                          method="Demo_Launcher_lang"))
    page1 += card(32, 140, 352, 148, "Capabilities",
                  "190 input formats, OCR and table models, four output "
                  "formats — read live from the engine in milliseconds.",
                  "Demo_Launcher_capabilities")
    page1 += card(400, 140, 352, 148, "Convert",
                  "Pick a sample, choose md / json / chunks / dclx, and read "
                  "the result envelope the component returns.",
                  "Demo_Launcher_convert")
    page1 += card(32, 304, 352, 148, "Queue",
                  "Four jobs on one instance: FIFO scheduling, live status, "
                  "cancellation, batch folder runs.",
                  "Demo_Launcher_queue")
    page1 += card(400, 304, 352, 148, "Errors",
                  "Nine ways to fail that are values, not exceptions: code, "
                  "message, details, raw envelope.",
                  "Demo_Launcher_errors")
    page1.append(label("statusLine", 32, 468, 500, 18, "Form.status", size=11,
                       color=MUTED))
    page1.append(text("hint", 32, 492, 736, 16,
                      "All conversions run locally. No file leaves the machine.",
                      11, color=MUTED))
    write("Demo_Launcher", form("Demo_Launcher", W, H, [page0, page1],
                                title="docling-4d demo"))


# --------------------------------------------------------------------------
# Demo_Capabilities
# --------------------------------------------------------------------------

def build_capabilities():
    W, H = 960, 700
    page0 = [rect("pageBg", 0, 0, W, H, PAGE_BG)]
    page1 = header("What the engine can do", "", W, height=76)
    sw, sh, gap = 216, 84, 16
    labels = [("statFormats", "statFormatsLabel", "input formats"),
              ("statOutputs", "statOutputsLabel", "output formats"),
              ("statFeatures", "statFeaturesLabel", "engine features"),
              ("statUpstream", "statUpstreamLabel", "Docling engine")]
    for i, (val, lab, caption) in enumerate(labels):
        x = 24 + i * (sw + gap)
        page1.append(rect(f"statBg{i}", x, 92, sw, sh, CARD, radius=10))
        page1.append(label(val, x + 16, 106, sw - 32, 26, f"Form.{val}", size=22,
                           bold=True, color=INK))
        page1.append(label(lab, x + 16, 138, sw - 32, 16, f"Form.{lab}", size=11,
                           color=MUTED))

    page1.append(text("formatsHeading", 24, 196, 400, 18, "Input formats", 13,
                      bold=True, color=INK))
    page1.append(field("inSearch", 24, 220, 260, 26, "Form.search",
                       placeholder="Filter by name",
                       method="Demo_Capabilities_filter"))
    page1.append(label("countLine", 296, 226, 320, 16, "Form.countLine",
                       size=11, color=MUTED))
    page1.append(listbox("lbFormats", 24, 258, 600, 374, "Form.formats", [
        ("fmtName", "Format", "This.name", 150, 140),
        ("fmtNote", "Notes", "This.note", 430, 300),
    ], method="Demo_Capabilities_formats", events=["onSelectionChange", "onClick"],
        current="Form.currentFormat"))

    page1.append(text("exclHeading", 648, 196, 288, 18, "Refused by policy", 13,
                      bold=True, color=INK))
    page1.append(label("inExcluded", 648, 220, 288, 140, "Form.excluded",
                       size=11, color=INK_SOFT, multiline=True))
    page1.append(text("resHeading", 648, 376, 288, 18, "Resources", 13,
                      bold=True, color=INK))
    page1.append(label("inResources", 648, 400, 288, 140, "Form.resources",
                       size=11, color=INK_SOFT, multiline=True))
    page1.append(text("featHeading", 648, 556, 288, 18, "Features", 13,
                      bold=True, color=INK))
    page1.append(label("inFeatures", 648, 578, 288, 40, "Form.features",
                       size=11, color=INK_SOFT, multiline=True))

    page1.append(button("btnOpen", 24, 644, 260, 28, "Open a sample in Convert",
                        "Demo_Capabilities_open"))
    page1.append(action_button("btnClose", 872, 644, 64, 28, "Close", "cancel"))
    write("Demo_Capabilities", form("Demo_Capabilities", W, H, [page0, page1],
                                    title="docling-4d · capabilities"))


# --------------------------------------------------------------------------
# Demo_Convert
# --------------------------------------------------------------------------

def build_convert():
    W, H = 1140, 780
    page0 = [rect("pageBg", 0, 0, W, H, PAGE_BG)]
    page1 = header("Convert a document", "", W, height=72)
    page1.append(text("lblSample", 24, 86, 300, 16, "Sample", 11, color=MUTED))
    page1.append(dropdown("samplePicker", 24, 110, 320, 26, "Form.sample",
                          SAMPLE_FILES, method="Demo_Convert_sample"))
    page1.append(text("lblTo", 360, 86, 160, 16, "Output format", 11,
                      color=MUTED))
    page1.append(dropdown("toPicker", 360, 110, 160, 26, "Form.to",
                          ["md", "json", "chunks", "dclx"],
                          method="Demo_Convert_to"))
    page1.append(label("statusLine", 600, 88, 470, 16, "Form.status", size=11,
                       color=ACCENT, bold=True, align="right"))
    page1.append(button("btnRun", 600, 110, 130, 26, "Convert",
                        "Demo_Convert_run", default=True))
    page1.append(button("btnCancel", 750, 110, 110, 26, "Cancel",
                        "Demo_Convert_cancel"))
    page1.append(button("btnReuse", 880, 110, 190, 26, "Reuse .dclx cache",
                        "Demo_Convert_reuse"))

    page1.append(checkbox("cbOcr", 24, 151, 116, 20, "Form.ocr", "OCR"))
    page1.append(checkbox("cbTables", 156, 151, 160, 20, "Form.tables",
                          "Table structure"))
    page1.append(checkbox("cbTextLayer", 332, 151, 180, 20, "Form.textLayer",
                          "Text layer only"))
    page1.append(text("lblPages", 528, 153, 46, 16, "Pages", 11, color=MUTED))
    page1.append(field("inPages", 586, 151, 72, 20, "Form.pages",
                       placeholder="1-2"))
    page1.append(text("lblChunker", 682, 153, 54, 16, "Chunker", 11,
                      color=MUTED))
    page1.append(dropdown("chunkerPicker", 744, 149, 130, 26, "Form.chunker",
                          ["hierarchical", "hybrid"]))
    page1.append(text("lblTokens", 890, 153, 62, 16, "Max tokens", 11,
                      color=MUTED))
    page1.append(field("inTokens", 968, 151, 54, 20, "Form.maxTokens"))
    page1.append(label("timingLine", 24, 184, 1092, 16, "Form.timing", size=11,
                       color=MUTED))
    page1.append(tab("tabOutput", 24, 206, 1092, 26,
                     ["Markdown", "JSON", "Chunks", "Envelope"]))

    page2 = [label("outMarkdown", 24, 240, 1092, 516, "Form.markdown",
                   size=12, color=INK, multiline=True)]
    page3 = [field("outJson", 24, 240, 1092, 516, "Form.jsonText", mono=True,
                   multiline=True)]
    page3[0][1]["enterable"] = False
    page3[0][1]["focusable"] = True
    page3[0][1]["wordwrap"] = "none"
    page3[0][1]["scrollbarHorizontal"] = "automatic"
    page3[0][1]["fill"] = "#FBFCFD"
    page4 = [listbox("lbChunks", 24, 240, 1092, 300, "Form.chunks", [
        ("chunkN", "#", "This.n", 44, 40),
        ("chunkHead", "Headings", "This.headings", 300, 180),
        ("chunkItems", "Items", "This.items", 140, 90),
        ("chunkText", "Text", "This.text", 593, 320),
    ], method="Demo_Convert_chunk")]
    page4.append(label("chunkPreview", 24, 548, 1092, 208, "Form.chunkText",
                       size=12, color=INK, multiline=True))
    page5 = [field("outEnvelope", 24, 240, 1092, 516, "Form.envelope",
                   mono=True, multiline=True)]
    page5[0][1]["enterable"] = False
    page5[0][1]["focusable"] = True
    page5[0][1]["wordwrap"] = "none"
    page5[0][1]["scrollbarHorizontal"] = "automatic"
    page5[0][1]["fill"] = "#FBFCFD"

    write("Demo_Convert", form("Demo_Convert", W, H,
                               [page0, page1, page2, page3, page4, page5],
                               title="docling-4d · convert"))


# --------------------------------------------------------------------------
# Demo_Queue
# --------------------------------------------------------------------------

def build_queue():
    W, H = 1120, 700
    page0 = [rect("pageBg", 0, 0, W, H, PAGE_BG)]
    page1 = header("A queue of conversions", "", W, height=72)
    page1.append(button("btnFill", 24, 88, 180, 26, "Queue 4 jobs",
                        "Demo_Queue_fill"))
    page1.append(button("btnCancel", 220, 88, 164, 26, "Cancel selected",
                        "Demo_Queue_cancel"))
    page1.append(button("btnBatch", 400, 88, 196, 26, "convertBatch folder",
                        "Demo_Queue_batch"))
    page1.append(label("statusLine", 616, 92, 480, 18, "Form.status", size=11,
                       color=ACCENT, bold=True))
    page1.append(listbox("lbQueue", 24, 124, 1072, 420, "Form.jobs", [
        ("qSeq", "#", "This.seq", 44, 40),
        ("qSource", "Source", "This.source", 210, 160),
        ("qTo", "To", "This.to", 80, 60),
        ("qStatus", "Status", "This.status", 110, 90),
        ("qMs", "ms", "This.ms", 80, 60),
        ("qNote", "Note", "This.note", 533, 300),
    ], method="Demo_Queue_select", current="Form.currentJob"))
    page1.append(text("lblLog", 24, 556, 200, 16, "Log", 11, color=MUTED))
    page1.append(label("inLog", 24, 576, 1072, 96, "Form.log", size=11,
                       color=INK_SOFT, multiline=True))
    write("Demo_Queue", form("Demo_Queue", W, H, [page0, page1],
                             title="docling-4d · queue"))


# --------------------------------------------------------------------------
# Demo_Errors
# --------------------------------------------------------------------------

def build_errors():
    W, H = 1120, 640
    page0 = [rect("pageBg", 0, 0, W, H, PAGE_BG)]
    page1 = header("Failure is a value", "", W, height=72)
    page1.append(listbox("lbCases", 24, 96, 420, 470, "Form.cases", [
        ("caseTitle", "Case", "This.title", 240, 180),
        ("caseCode", "Expected code", "This.code", 165, 150),
    ], method="Demo_Errors_select",
        events=["onSelectionChange", "onClick"], current="Form.currentCase"))
    page1.append(field("outDetail", 476, 96, 620, 470, "Form.detail", mono=True,
                       multiline=True))
    page1[-1][1]["enterable"] = False
    page1[-1][1]["focusable"] = True
    page1[-1][1]["wordwrap"] = "none"
    page1[-1][1]["scrollbarHorizontal"] = "automatic"
    page1[-1][1]["fill"] = "#FBFCFD"
    page1.append(button("btnRun", 24, 586, 200, 28, "Run selected case",
                        "Demo_Errors_run", default=True))
    page1.append(label("verdictLine", 240, 590, 856, 20, "Form.verdict",
                       size=12, bold=True, color=INK))
    write("Demo_Errors", form("Demo_Errors", W, H, [page0, page1],
                              title="docling-4d · errors"))


if __name__ == "__main__":
    build_launcher()
    build_capabilities()
    build_convert()
    build_queue()
    build_errors()
