# Findings

What cost time while building this demo, in the order it was hit. Each entry has the
symptom as it appeared, the cause, what fixed it, and where it can be seen in the
repository. Measured on 4D 21.2 LTS build 100695 (macOS arm64) and docling-4d 0.1.0
(Docling 2.94.2) unless stated otherwise.

## 1. `dependencies.json` reads `version`, not `tag`

**Symptom.** A project whose `dependencies.json` says `"tag": "0.1.0"` opens, but every
`cs.docling.…` class fails to resolve. Nothing is fetched, nothing is reported in the
window.

**Cause.** The dependency block has three keys -- `github`, `version`, `archive` -- and
`version` is the one 4D matches against the release tag. `tag` is ignored. The component's
own README shows `tag`.

**Fix.** [`Project/Sources/dependencies.json`](../Project/Sources/dependencies.json) uses
`"version": "0.1.0"`.

## 2. `Resources/` is beside `Project/`, not inside it

**Symptom.** `Localized string("Window_Launcher")` returns `""`. The XLIFF file is valid,
its `trans-unit` IDs match, and `Resources/ja.lproj/demoJA.xlf` is right there -- inside
`Project/`.

**Cause.** A 4D project has two roots. `Project/` holds sources (`Sources/`, `Forms/` are
inside it), while `Resources/` is a **sibling** of `Project/`. `/RESOURCES/`,
`Get 4D folder(Current resources folder)` and `Localized string` all resolve to the
sibling. An XLIFF under `Project/Resources/` is invisible to all three, and so is a sample
file put there.

**Fix.** Everything the running application reads at runtime lives in the top-level
`Resources/`: `samples/`, `en.lproj/`, `ja.lproj/`.

## 3. `String($n; "0.0")` prints `<<<` when the digits do not fit

**Symptom.** A file size column rendered `<<< KB` instead of `66.0 KB`. No error, no
warning: the acceptance run caught it on every sample, which is the reason to have an
acceptance run.

**Cause.** In a 4D number format each `0` before the decimal point is a **required** digit.
`"0.0"` has room for one integer digit, so 66 prints as `<<<`.

**Fix.** Widen the format (`"#,##0.0"`); `#` is optional. `DemoKit.bytes()`.

## 4. `var $a, $b : Text` is a syntax error

**Symptom.** `[58] A ")" was expected.` on a line that looks like documented 4D.

**Cause.** The declaration list separator is `;` only. Commas are accepted in `#DECLARE`
parameters, not in `var`.

**Fix.** `var $a; $b : Text`. Worth a project-wide check, because the mistake is invisible
in review and was reintroduced twice.

## 5. `: Else` is invalid inside `Case of`

**Symptom.** A syntax error in a `Case of` block whose last branch was written `: Else`,
which is the shape of an `If`/`Else if` chain.

**Fix.** The default branch is `Else` without the colon. Every other branch keeps it.

## 6. A zero-argument class function needs `()`

**Symptom.** `[54] Argument types are incompatible` (or `314`) on
`cs.DemoKit.me.samples`, a `Function samples()` with no parameters.

**Cause.** Without parentheses 4D reads the name as a property of the singleton, and the
object it finds is not compatible with the declared result type.

**Fix.** `cs.DemoKit.me.samples()` -- always parenthesise, even with no arguments.

## 7. `Folder(fk temporary folder)` does not exist

**Symptom.** `[-10716] Object or Collection Expected`.

**Cause.** `fk temporary folder` is not a supported selector. The temporary folder is a
**path** constant, so the overload that takes a platform path is the one to use.

**Fix.** `Folder(Temporary folder; fk platform path)`. The same applies to the database
folder: `Folder(Get 4D folder(Database folder); fk platform path)`, otherwise
`[3] A valid posix path was expected` -- a `Folder` built from a bare path string is
interpreted as a 4D path expression.

## 8. A shared write in a worker needs `Use`

**Symptom.** `[-10719] Shared Object needs a "Use" before altering a property` from a method
running in a worker process, on a write that looks like ordinary code.

**Fix.** `Use (Storage)` / `End use` around every first write, including in the worker that
delivers the asynchronous callback (`Demo_SelfTest_asyncDone`).

## 9. Storage restored from a previous session refuses nested writes

**Symptom.** The second launch of the built application showed a modal error dialog and no
window:

```
"DemoKit.applyLanguage" 行番号 381 - [-10702] 書き込み不可のオブジェクトプロパティに設定…
```

then, after moving the write inside `Use (Storage)`:

```
[-10719] 共有オブジェクトはプロパティの変更の前に"Use"が必要です
```

**Cause.** `Storage` is persisted in the data file. An object restored from a previous
session does not accept a **nested** write, neither through a local reference
(`$settings.language:=…` after `Use ($settings)`) nor through its path inside
`Use (Storage)` (`Storage.demo_settings.language:=…`). Only a write to `Storage`'s own
property is accepted in every case. A `tool4d --dataless` run never restores `Storage`, so
no headless test can see this: the acceptance run stayed green while the application could
not start.

**Fix.** `DemoKit.applyLanguage()` replaces the object instead of mutating it:

```4d
Use (Storage)
	Storage.demo_settings:=New shared object("language"; $language)
End use
```

and `Start` wraps the call in `Try … Catch`, because starting in the wrong language is
better than a modal dialog at startup.

**Lesson.** Run the real application with a real data file at least once before publishing.
The headless gate did not merely miss the bug, it reported success 41 times.

## 10. A dropdown bound to `Form.sample` hung the form

**Symptom.** `Demo_Convert` never appeared. `Open form window` + `DIALOG` returned, `On Load`
ran (`Form.ready` was `True`), and then the window sat there forever -- no error, no dialog,
no log line.

**Cause.** Bisecting the form's 22 objects: the dropdown whose `dataSource` was
`Form.sample` (a `choiceList` with `saveAs: "value"`). Renaming the object changed nothing;
changing the data source to `Form.to` opened the form in three seconds. The value did not
matter either -- storing `"md"` in `Form.sample` still hung, so it is the data-source
expression, not the content or the list.

**Fix.** The key is now `Form.source` (`Demo_Convert_init`, `Demo_Convert_start`,
`Demo_Capabilities_open`, the form JSON). The form opens in 3 s.

**Status.** Unexplained. `Form.sample` is not a documented reserved name, and the same
object shape with `Form.to` or `Form.chunker` is fine. Nothing else in the demo changed;
if a future build opens the original form correctly, this entry is obsolete.

## 11. `FORM SCREENSHOT` (live) hangs on one form

**Symptom.** Capturing the five forms at runtime with the `4dcli` dialog chain worked for
four of them (Launcher, Capabilities, Queue, Errors). `Demo_Convert` never wrote a PNG and
the process had to be killed after 90 s -- with the form that opens fine in 3 s.

**Cause.** Not established. The one-argument live capture (`FORM SCREENSHOT($picture)`) is
the difference: the two-argument form renders the editor template and does not hang. The
form has six pages and a tab control, which is the only structural difference from the four
that capture reliably.

**Fix.** No capture of that form; the README describes it instead. The four runtime captures
in `docs/images/` are real windows, taken with the dialog chain and the form's own `On Load`
data.

## 12. `FORM SCREENSHOT` in `tool4d` raises `[-10701]`

**Symptom.** A capture probe run under `tool4d` died with `[-10701] Undefined Object` at the
first `Form.xxx` assignment.

**Cause.** `Form` exists only inside a form's own process. A startup method is not a form
process, so any `Demo_*_init` that fills `Form` cannot run there.

**Fix.** Capture with the GUI application, where `DIALOG` exists, and keep the probes out of
the committed project.

## 13. `PackageManager` complains even when the component resolves

**Symptom.** Every `tool4d` run prints, on stderr:

```
PackageManager No component to fetch dependencies ()
PackageManager Dependency 'docling-4d' cannot be found ()
```

while `cs.docling.Docling.new()` works and all 41 checks pass.

**Cause.** `tool4d` has no package manager session, so it reports the dependency and then
loads the class from the staged `Components/docling-4d.4dbase` anyway.

**Consequence.** Do not gate a script on stderr being empty. Gate on the harness's own
marker (`self-test: … failure(s)`) or on the report file.

## 14. The acceptance run must not trust the exit code

**Symptom.** None here, because the harness was built the other way round -- worth recording
because the opposite is the default assumption.

**Cause.** A failed `ASSERT` aborts the startup method and 4D still exits `0` under
`tool4d`; an interpreted runtime error inside the startup method behaves the same way. The
error appears on stderr and the statements after it never run.

**Fix.** `Demo_SelfTest` counts its own failures, writes `output/selftest.json`, prints a
single summary line, and ends with `QUIT 4D($failures)`. The wrapper reads the summary line,
not `$?`.

## 15. Audio and ASR are excluded from the samples

**Symptom.** Two measured failures, both with a 16 kHz mono WAV generated by
`scripts/make_samples.py`:

- the timestamps stretched: 9.17 s of audio produced segments up to 27 s;
- a 44.1 kHz mono file was transcribed as garbled katakana.

**Cause.** Not established; both are engine-side behaviours of the ASR model in this build.

**Fix.** No audio sample ships, and the Capabilities form lists the format as excluded
anyway (`excludedInputFormats` contains the video containers, and the audio path is not part
of this demo). Documented here so the next person does not re-derive it.

## 16. `SET DATABASE LOCALIZATION` only affects what is drawn next

**Symptom.** A language switch relabelled nothing.

**Cause.** Labels are resolved when the form is loaded. Changing the database language does
not redraw a form that is already displayed.

**Fix.** The launcher closes itself and reopens (`Demo_Launcher_lang` → `Demo_OpenForm`).
The cost is a window flicker; the alternative is reloading every form by hand.

## 17. A list box needs 15 px of its width for the scrollbar

**Symptom.** The last column was clipped at the right edge of every list box.

**Cause.** The vertical scrollbar is drawn inside the object's width.

**Fix.** Leave at least 15 px between the last column's width and the list box width, and let
the last column stretch (`scripts/build_forms.py`, `columnWidths`).

## 18. The startup method re-enters itself through worker 1

**Symptom.** Opening a second window from the menu started a second copy of `Start`.

**Cause.** `Start` runs in the application process, which is also the process that owns the
first window; a second call while the first dialog is open re-enters it.

**Fix.** `Start` hands the work to worker 1 and returns:
`CALL WORKER(1; Current method name; {})`, with a guard (`$reentry`) so the worker's own
call is the one that builds the window.

## 19. A fresh clone: the IDE resolves the dependency, `tool4d` does not

**Symptom.** Two different answers from the same clone. Opened in the 4D IDE, the project
runs with no setup. Opened with `tool4d`, it stops at

```
PackageManager No component to fetch dependencies ()
PackageManager Dependency 'docling-4d' cannot be found ()
tool4d.4DRT [-10716] Object or Collection Expected. (task=-1, taskName=Main task)
```

and the shell still reports exit code `0`.

**Cause.** Only the full IDE acts on `Project/Sources/dependencies.json`; `tool4d` loads
`Components/<Name>.4dbase` beside `Project/` and nothing else. When the class is missing,
`cs.docling.Docling.new()` yields Null, the first property access raises `[-10716]`, and the
startup method aborts -- which `tool4d` does not turn into a non-zero status.

**Where the IDE puts it.** Not in the project:

```
~/Library/Caches/4D/Dependencies/.github/miyako/docling-4d/0.1.0/
    docling-4d.4DZ  Libraries/  Resources/  Documentation/
```

and `userPreferences.<user>/dependencies-lock.json` records the resolution --

```json
{ "github": "miyako/docling-4d", "version": "0.1.0", "loaded": true, "found": true,
  "path": "…:Library:Caches:4D:Dependencies:.github:miyako:docling-4d:0.1.0:" }
```

-- which is the fastest way to prove a dependency resolved without opening a window.

**One more first-launch step.** A clone has no data file, so 4D asks "create or select a
data file" before the project opens. Accept the default; `Data/` is git-ignored.

**Fix.** [`AGENTS.md`](../AGENTS.md) tells a headless run to stage
`Components/docling-4d.4dbase` first, and the README says the same next to the acceptance
command. Verified end to end: a fresh clone plus a staged component gives
`self-test: 41 checks, 0 failure(s), 45061 ms`.
