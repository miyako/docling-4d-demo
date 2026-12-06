![version](https://img.shields.io/badge/version-21-3B69E9)
![platform](https://img.shields.io/static/v1?label=platform&message=mac-arm%20|%20mac-intel%20|%20win-64&color=blue)

# docling-4d-demo

[日本語](#日本語) | [English](#english)

---

## 日本語

[docling-4d](https://github.com/miyako/docling-4d) を 4D のアプリからそのまま使うデモです。
文書を入れると Markdown / JSON / チャンク / `.dclx` が出てきます。実行時にネットワークも
Python もモデル取得もありません。エンジンはコンポーネントに同梱されています。

画面は 5 つ。失敗の種類は 9 つ。共有シングルトンが 1 つ。言語は 2 つ。画面に出る値は
すべてエンジンが返した実測値で、モックはありません。

![docling-4d デモのランチャー](docs/images/Demo_Launcher-ja.png)

### このデモでわかること

- **`capabilities()` を起動時に読む。** 入力 225 形式とその説明、受け付けない 9 形式、
  上流 Docling のバージョン、プラットフォームが、ハードコードではなくエンジンから
  そのまま画面に出ます（`Demo_Capabilities_init`）。
- **同じ呼び出しが 4 つの出力を返す。** `to` に `md` / `json` / `chunks` / `dclx` を
  指定するだけで、`value` の型がテキスト・オブジェクト・BLOB に変わります
  （`DemoKit.pack()` が表示用に正規化）。
- **`output: "file"` で `4D.File` を受け取れる。** 一時フォルダに書き出させ、その
  `.dclx` を次の変換の入力に渡す二段目の変換が Convert 画面の `Reuse` です
  （`Demo_Convert_start` の `$reuse` 経路）。
- **`convertAsync` + `cancel()` + `jobs()`。** 1 インスタンスは 1 文書ずつ変換し、
  残りは FIFO で待ちます。Queue 画面が 4 ジョブを積んで状態を追い、個別に取り消します
  （`Demo_Queue_fill`、`Demo_Queue_cancel`）。
- **非同期の戻りはフォームのプロセスに届く。** コールバックは `CALL FORM` で起動元の
  ウィンドウに配送されるので、`Form` がそのまま使えます（`Demo_AsyncDone`）。
- **失敗も同じ形で返る。** 9 通りの失敗を Errors 画面から 1 つずつ起こし、返る
  `error.code` を確認できます。同じメソッド `Demo_Errors_invoke` を検証実行も使うので、
  画面と受け入れテストが同じコードを通ります。
- **UI は英語と日本語。** すべてのラベル・ボタン・タブ・列見出し・メニュー・
  ウィンドウタイトルが `:xliff:ID` で、`Resources/ja.lproj/demoJA.xlf` から解決されます。

### はじめかた

必要なもの: **4D 21.2 LTS 以降**（開発は 21.2 LTS build 100695）、macOS（arm64 / Intel）
または Windows。ディスクは約 1.2 GB 空けてください（コンポーネント 1.1 GB のうち
モデルが 881 MB）。

```sh
git clone https://github.com/miyako/docling-4d-demo.git
```

`Project/docling-4d-demo.4DProject` を 4D で開くと、まずデータファイルを作るか選ぶか
聞かれます（既定のままで構いません）。続いて 4D が
[`Project/Sources/dependencies.json`](Project/Sources/dependencies.json) の宣言に従って
コンポーネントを取得し、読み込みます（初回のみ・ネットワークが必要）。取得物は
`~/Library/Caches/4D/Dependencies/.github/miyako/docling-4d/0.1.2/` に置かれ、
`userPreferences.<user>/dependencies-lock.json` に `loaded: true` とそのパスが残ります。
プロジェクトの中には何も書き込まれません。

取得できない環境では、展開した `docling-4d.4dbase` を `Project/` の隣の `Components/`
に置いてください。このフォルダは 1 GB を超えるので意図的に git 管理外です。

起動するとランチャーが開きます。メニューの `デモ` から各画面に移れます。

### デモの進めかた

1. **Capabilities** -- 読み込みだけで 225 行が埋まります。`pdf` や `docx` で絞り込むと、
   その形式の説明（`formatNotes()`）が残ります。ここに出る数字はすべて
   `capabilities()` の戻り値です。

   ![機能ブラウザ](docs/images/Demo_Capabilities-ja.png)

2. **Convert** -- サンプル（`report_en.pdf` など 7 種類）、出力形式、OCR・表構造・
   テキスト層のみ、`pages`、分割方式、最大トークンを選んで `Convert`。
   変換はワーカーで走るので、その間もウィンドウは操作できます。
   - `report_en.pdf` → `md` は約 620 ms。同じ PDF を `textLayerOnly` にすると 120 ms
     （レイアウト解析を捨てる代わり）。
   - `scan_en.png` は OCR 経路で約 610 ms。
   - `Reuse` はまず `.dclx` を作り、それを入力に変換し直します。2 回目は
     レイアウトも OCR も走らないので、結果が直接変換と一致することを確認できます。
   - 各タブ（Markdown / JSON / Chunks / Envelope）は同じ 1 回の変換結果の別の見え方です。
3. **Queue** -- `Fill` で 4 ジョブを積みます。`queued → running → succeeded` が
   1 件ずつ進み、`Cancel` は実行中の 1 件に効きます。`convertBatch` はフォルダ一括です。

   ![ジョブキュー](docs/images/Demo_Queue-ja.png)

4. **Errors** -- 9 つの失敗を選んで `Run`。返るコードが期待どおりかを見ます。

   ![エラー一覧](docs/images/Demo_Errors-ja.png)

### しくみ

```
Project/Sources/
  Classes/DemoKit.4dm          共有シングルトン: サンプル一覧、形式メモ、整形、言語
  Methods/
    Start.4dm                  ウィンドウの再利用、メニューバー、言語の適用
    Demo_OpenForm.4dm          ダイアログを開く（同じ画面が開いていれば再利用）
    Demo_*_init.4dm            フォーム読み込み時にエンジンを読む
    Demo_Convert_start.4dm     変換の開始（同期・非同期・キャッシュ経路）
    Demo_Convert_onAsync.4dm   ワーカーから届くコールバック
    Demo_Queue_fill.4dm        4 ジョブを積む
    Demo_Errors_invoke.4dm     9 つの失敗（Form を使わないので両方の経路で共用）
    Demo_SelfTest*.4dm         受け入れテスト
  Forms/                       5 つのフォーム
Resources/
  samples/                     サンプル 7 点（生成物）
  en.lproj/ ja.lproj/          XLIFF（生成物）
scripts/                       フォーム・XLIFF・サンプルの生成スクリプト
```

決まった形は 2 つだけです。

- **エンベロープ。** すべての呼び出しが `{ok; exitCode; stdout; stderr; value; meta; error}`
  を返します。成功なら `value` と `meta`（`format` / `sourceName` / `durationMs`）、
  失敗なら `error.code` と `error.message`。
- **`ok` を見る。** 例外ではなく戻り値で失敗が返るので、画面のコードは
  `If (Bool($job.ok))` の 1 行で分岐できます。

### データを作り直すには

サンプルは実在の文書ではなく、スクリプトが生成した架空のものです。

```sh
python3 scripts/make_samples.py        # Resources/samples/ の 7 点
python3 scripts/build_forms.py         # 5 つの .4DForm
python3 scripts/build_localisation.py  # Resources/{en,ja}.lproj/*.xlf
```

フォームの寸法と文字列は生成側が持ちます。文言を足すときは
`scripts/strings.py` に英語と日本語を並べて書き、2 つのスクリプトを流し直します。

### 受け入れテスト

画面を開かずに全部を確認できます。

```sh
tool4d --dataless --skip-onstartup --startup-method=Demo_SelfTest \
       --project="$PWD/Project/docling-4d-demo.4DProject"
```

41 項目・約 42 秒。結果は `output/selftest.json`、終了コードは失敗件数です。

`tool4d` は `dependencies.json` を見ません。4D で一度も開いていないクローンでは、
先にコンポーネントを `Components/` に置いてください。無い場合、クラスが解決できず
`[-10716] Object or Collection Expected` で止まります。このときの終了コードは `0`
なので、判定は要約行で行います。

```
self-test: 41 checks, 0 failure(s), 42559 ms
```

### 参考

- [docling-4d](https://github.com/miyako/docling-4d)
- [Docling](https://github.com/docling-project/docling)

---

## English

A 4D project that uses [docling-4d](https://github.com/miyako/docling-4d) from an
application: documents in, Markdown / JSON / chunks / `.dclx` out. No network, no Python
and no model download at runtime -- the engine ships inside the component.

Five forms, nine documented failures, one shared singleton, two languages. Every value on
screen is a real result from the engine; nothing is mocked.

![the docling-4d demo launcher](docs/images/Demo_Launcher.png)

### What it demonstrates

- **`capabilities()` read at load time.** 225 input formats with their notes, the nine
  formats the engine refuses, the upstream Docling version and the platform come from the
  engine, not from a hardcoded list (`Demo_Capabilities_init`).
- **One call, four outputs.** Change `to` to `md`, `json`, `chunks` or `dclx` and `value`
  changes type with it -- text, object, BLOB (`DemoKit.pack()` normalises that for
  display).
- **`output: "file"` returns a `4D.File`.** The Convert form's `Reuse` path converts to
  `.dclx` in a temporary folder, then converts that file again: the second pass skips
  layout and OCR (`Demo_Convert_start`, `$reuse`).
- **`convertAsync`, `cancel()` and `jobs()`.** One instance converts one document at a
  time and queues the rest FIFO; the Queue form stacks four jobs, follows their status and
  cancels one (`Demo_Queue_fill`, `Demo_Queue_cancel`).
- **The callback arrives in the window's own process.** It is delivered with `CALL FORM`,
  so `Form` is bound and no `EXECUTE METHOD` hop is needed (`Demo_AsyncDone`).
- **Failures use the same envelope as successes.** Nine cases, one per `error.code`, and
  the acceptance run calls the same `Demo_Errors_invoke` the Errors form calls.
- **English and Japanese.** Every label, button, tab, list box header, menu item and window
  title is an `:xliff:ID` resolved from `Resources/<lang>.lproj/*.xlf`.
- **Generated forms and generated strings.** Geometry lives in `scripts/build_forms.py`,
  copy in `scripts/strings.py`; a form cannot reference an ID that has no translation.

### Key commands

| Command | What the demo uses it for |
| --- | --- |
| `cs.docling.Docling.new()` | one instance per window; `capabilities()` answers what the build accepts |
| `convertAsync($src; $opts; $callback)` | Convert and Queue: returns a job, calls back with the envelope |
| `cancel($jobId)` | the Cancel button, and the `cancelled` error case |
| `jobs()` | the queue table: `seq`, `status`, `format`, timings |
| `convertBatch($folder; $opts)` | one row per file, one conversion at a time |
| `convertFile` / `convertBlob` / `convertText` | the harness, and the `invalid_input` cases |
| `terminate($waitMs)` | on window close: stop the engine, keep the app responsive |

### Requirements

- **4D 21.2 LTS or later** (developed on 21.2 LTS build 100695), macOS arm64 / macOS Intel
  or Windows. The component ships universal macOS binaries and Windows executables.
- About 1.2 GB of disk: the component is 1.1 GB, of which the models are 881 MB.
- Network on first launch, to fetch the dependency.

### Getting started

```sh
git clone https://github.com/miyako/docling-4d-demo.git
```

Open `Project/docling-4d-demo.4DProject`. 4D asks for a data file the first time (accept
the default), then reads
[`Project/Sources/dependencies.json`](Project/Sources/dependencies.json) and installs
`docling-4d` from its GitHub release (first launch only). The release asset lands in
`~/Library/Caches/4D/Dependencies/.github/miyako/docling-4d/0.1.2/` and is loaded from
there; `userPreferences.<user>/dependencies-lock.json` records `loaded: true` and that
path. Nothing is written into the project, so a clone stays about 4 MB.

If the fetch is not possible in your environment, unzip `docling-4d.4dbase` into
`Components/` next to `Project/` -- the manager picks that up first. The folder is
git-ignored because a demo repository should not carry a gigabyte.

The launcher opens on start; the `Demo` menu moves between the five forms.

### Running the demo

1. **Capabilities** -- fills itself on load. Type `pdf` or `docx` in the filter to see one
   family with its per-format note (`formatNotes()`). Every number here comes from
   `capabilities()`.

   ![capability browser](docs/images/Demo_Capabilities.png)

2. **Convert** -- pick a sample (`report_en.pdf` and six others), a target format, then
   toggle OCR, table structure, `textLayerOnly`, `pages`, chunker and max tokens.
   - `report_en.pdf` → `md` takes about 620 ms; the same file with `textLayerOnly` takes
     120 ms, because layout analysis is skipped.
   - `scan_en.png` goes through OCR and takes about 610 ms.
   - `Reuse` converts to `.dclx` first and then converts that file: the second pass runs
     neither layout nor OCR, and the result is identical to the direct conversion.
   - The four tabs (Markdown / JSON / Chunks / Envelope) are four views of the same single
     conversion.

3. **Queue** -- `Fill` stacks four jobs; `queued → running → succeeded` advances one at a
   time; `Cancel` settles the running one.

   ![the job queue](docs/images/Demo_Queue.png)

4. **Errors** -- nine cases, one button each. This is the table behind the form:

   | Case | What it tries | `error.code` |
   | --- | --- | --- |
   | output | `to: "pdf"` | `unsupported_output` |
   | option | an unknown option key | `invalid_options` |
   | pages | `pages: "9-3"` | `invalid_options` |
   | missing | a file that is not there | `invalid_input` |
   | filename | `convertText` with a blank name | `invalid_input` |
   | destination | an output folder that does not exist | `invalid_path` |
   | video | `movie.mp4` | `unsupported_input` |
   | timeout | `timeoutMs: 1` | `timeout` |
   | cancel | `convertAsync` then `cancel()` | `cancelled` |

   ![the error browser](docs/images/Demo_Errors.png)

The order of validation is worth knowing: options, then the filename hint, then the source,
then the destination folder, and only then the engine's verdict on the file type -- so a
type check needs a file that exists.

### How it works

```
Project/Sources/
  Classes/DemoKit.4dm          shared singleton: samples, format notes, packing, language
  Methods/
    Start.4dm                  reusable window, menu bar, language
    Demo_OpenForm.4dm          open or reuse a dialog
    Demo_*_init.4dm            form load: read the engine, fill the form
    Demo_Convert_start.4dm     start a conversion (sync, async, cache path)
    Demo_Convert_onAsync.4dm   the callback, called from the worker
    Demo_Queue_fill.4dm        four jobs, FIFO, live status
    Demo_Errors_invoke.4dm     the nine failures, Form-free so both paths share them
    Demo_SelfTest*.4dm         the acceptance run
  Forms/                       the five forms
Resources/
  samples/                     seven documents, generated
  en.lproj/ ja.lproj/          XLIFF, generated
scripts/                       form, XLIFF and sample generators
```

Every call returns the same envelope, including the failures:

```json
{ "ok": true,
  "exitCode": 0,
  "stdout": "…", "stderr": "",
  "value": "# Report\n\n…",
  "meta": { "format": "md", "upstreamVersion": "2.94.2",
            "sourceName": "report_en.pdf", "durationMs": 617 } }
```

```json
{ "ok": false,
  "exitCode": 1,
  "error": { "code": "unsupported_output", "message": "…", "details": { "…": "…" } },
  "value": null, "meta": null }
```

`DemoKit.pack()` turns that into something a form can show: a byte count for a blob, a path
for a file, pretty-printed JSON for an object -- one code path for four output types.

`convertAsync` reports through `jobs()` with `queued → running → succeeded | failed |
cancelled`. Cancelling settles in about the time one conversion takes, because the engine
is already inside it.

### Points of interest

| File | Why read it |
| --- | --- |
| [`Project/Sources/Classes/DemoKit.4dm`](Project/Sources/Classes/DemoKit.4dm) | the only class: sample list, per-format notes, `pack()`, language |
| [`Project/Sources/Methods/Demo_Errors_invoke.4dm`](Project/Sources/Methods/Demo_Errors_invoke.4dm) | nine failures in one Form-free method, shared by the window and the harness |
| [`Project/Sources/Methods/Demo_Convert_start.4dm`](Project/Sources/Methods/Demo_Convert_start.4dm) | the async job, the cancel, and the two-step `.dclx` path |
| [`scripts/build_forms.py`](scripts/build_forms.py) | the five forms as code, including the `:xliff:` rewriting |

### Measurements

tool4d 21.2, models warm, macOS arm64 -- the numbers the acceptance run reports:

| Work | Time |
| --- | --- |
| `report_en.pdf` → md / json / chunks / dclx | 617 / 616 / 619 / 615 ms |
| the same PDF, `textLayerOnly` | 120 ms |
| `spec.docx`, `sales.xlsx`, `page.html`, `notes.md` → md | 123 / 124 / 126 / 126 ms |
| `scan_en.png` (OCR) → md | 614 ms |
| `.dclx` → md (reuse) | 617 ms, identical to the direct result |
| `convertBatch`, 3 documents | 125 ms of scheduling, one conversion at a time |

### The acceptance run

```sh
tool4d --dataless --skip-onstartup --startup-method=Demo_SelfTest \
       --project="$PWD/Project/docling-4d-demo.4DProject"
```

41 checks, about 42 s, a machine-readable report in `output/selftest.json`, and an exit code
equal to the number of failed checks.

`tool4d` does not act on `dependencies.json`; in a clone that has never been opened in 4D,
stage the component first (`cp -R docling-4d.4dbase Components/`, or unzip the release
asset there). Without it the classes do not resolve and the run stops at
`[-10716] Object or Collection Expected` -- with exit code `0`, which is why the wrapper
reads the summary line. It converts every sample, walks the four output
formats, proves the `.dclx` cache reproduces the direct result, runs `convertBatch`,
exercises all nine error cases through `Demo_Errors_invoke`, drives the asynchronous
callback in a worker process, and reads a localised string in both languages.

```
self-test: 41 checks, 0 failure(s), 42559 ms
```

### Rebuilding the data

The samples are fictitious and generated, not real documents.

```sh
python3 scripts/make_samples.py        # the seven files in Resources/samples/
python3 scripts/build_forms.py         # the five .4DForm sources
python3 scripts/build_localisation.py  # Resources/{en,ja}.lproj/*.xlf
```

Geometry and copy live in the generators: to add a string, write the English and the
Japanese next to each other in `scripts/strings.py` and re-run the two build scripts.

### Points that cost time

The chokepoints, the failures and the findings are written down in
[`Documentation/findings.md`](Documentation/findings.md), with the version, the symptom and
the fix. Three of them shape this repository:

1. **`dependencies.json` uses `version`, not `tag`.** The component's README shows
   `"tag": "0.1.0"`; 4D reads `version`, so with `tag` the dependency silently never
   resolves.
2. **`Resources/` sits beside `Project/`, not inside it.** `/RESOURCES/`,
   `Get 4D folder(Current resources folder)` and `Localized string` agree on that, and an
   XLIFF in `Project/Resources/` is invisible to all three.
3. **A dropdown bound to `Form.sample` hung the form.** Renaming the key to `Form.source`
   fixed it; the same object with any other data source opens in three seconds.

## References

- [docling-4d](https://github.com/miyako/docling-4d) -- the component, its envelope and its
  options
- [Docling](https://github.com/docling-project/docling) -- the upstream engine and its model
  releases
- [4D forms and objects](https://developer.4d.com/docs/FormObjects/overview) -- the
  properties the generated `.4DForm` files use
- [miyako/skills](https://github.com/miyako/skills) -- the skill set this project was built
  with

Licence: MIT for this demo. The engine follows
[docling-4d](https://github.com/miyako/docling-4d) and
[Docling](https://github.com/docling-project/docling).
