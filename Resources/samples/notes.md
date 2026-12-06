# Notes on docling-4d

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
