# Working on this repository

A 4D 21 project demonstrating [docling-4d](https://github.com/miyako/docling-4d). Read
[`README.md`](README.md) first; this file is the short list of rules and commands an agent
or a contributor needs before touching anything.

## Ground rules

* **The forms are generated.** Do not hand-edit `Project/Sources/Forms/*/`. Edit
  `scripts/build_forms.py`, then run `python3 scripts/build_forms.py` and
  `python3 scripts/build_localisation.py`. A form that is edited by hand loses its
  `:xliff:` IDs on the next build.
* **The strings are generated.** Every user-visible string is in `scripts/strings.py` with
  its English and Japanese text side by side. Never add a literal to a form.
* **Samples are generated and fictitious.** `python3 scripts/make_samples.py`. Do not commit
  a real document.
* **`Resources/` is beside `Project/`.** Runtime files (samples, `.lproj`) go there, never
  inside `Project/`.
* **No machine paths** in committed files: no `/Users/…`, no `/tmp/…`, no drive letters.
  Samples are addressed as `/RESOURCES/samples/<name>`, which the runtime resolves.
* **No scratch harness methods.** Probes used to take a screenshot or to bisect a form are
  deleted before the commit; if an invocation is worth keeping, it belongs in
  `README.md`/`Documentation/`, not in `Project/Sources/Methods/`.
* **Check the syntax before every commit.** Both `tool4d` and the LSP gate must be clean:

  ```sh
  tools/4dlsp/tool4d-lsp-stdio check-syntax \
      --tool "/Applications/4D 21.2 LTS (100695)/tool4d.app/Contents/MacOS/tool4d" \
      --project "$PWD/Project/docling-4d-demo.4DProject"
  ```

  `0 diagnostic(s)` per file, no errors, is the bar. Keep `tools/` out of the commit.

## Verifying

The whole application is checked without a window:

```sh
"/Applications/4D 21.2 LTS (100695)/tool4d.app/Contents/MacOS/tool4d" \
    --dataless --skip-onstartup --startup-method=Demo_SelfTest \
    --project="$PWD/Project/docling-4d-demo.4DProject"
```

Expect a single line, `self-test: 41 checks, 0 failure(s), … ms`, a JSON report in
`output/selftest.json`, and an exit code equal to the failure count.

`tool4d` prints `PackageManager … 'docling-4d' cannot be found ()` on stderr even when
everything passes: it has no package manager session and loads the class from
`Components/docling-4d.4dbase` regardless. Do not treat that line as a failure.

**In a clone that has never been opened in 4D, stage the component first.** The IDE resolves
`dependencies.json` into `~/Library/Caches/4D/Dependencies/`, but `tool4d` does not read that
file at all. Without `Components/docling-4d.4dbase` the run dies at
`[-10716] Object or Collection Expected` -- and exits `0`, so a wrapper that trusts `$?`
reports success. Copy the cached component, or unzip the release asset, into `Components/`.

**A green acceptance run is not enough.** It runs `--dataless`, so `Storage` is never
restored and a modal error at startup is invisible to it. Once per change to startup,
language, or `Storage`, open the real application with a real data file:

```sh
"/Applications/4D 21.2 LTS (100695)/4D.app/Contents/MacOS/4D" \
    --project="$PWD/Project/docling-4d-demo.4DProject"
```

A dialog is the failure mode, and it does not appear in any log. Close the window when
done; the `Data/` folder it creates is git-ignored.

## Shapes to keep

* Every engine call returns an envelope: `{ok; exitCode; stdout; stderr; value; meta;
  error}`. Branch on `ok`, read `error.code` -- do not wrap these calls in `Try`.
* Form code calls project methods; the project methods do not read `Form` when the
  acceptance run also needs them (`Demo_Errors_invoke` is the model).
* Async delivery is `CALL FORM` into the window that started the job. The callback method
  runs in that window's process, so `Form` is bound and no `EXECUTE METHOD` is needed.
* A shared write in a worker needs `Use (Storage)`; a write to `Storage`'s own property is
  the only one that also survives a restore (`Documentation/findings.md` §9).

## Documentation

`Documentation/findings.md` is the log of what cost time, with version, symptom and fix.
Add an entry when a 4D or docling-4d behaviour costs more than a few minutes; it is the
most-read file in the repository after the README.
