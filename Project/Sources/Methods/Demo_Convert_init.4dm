// Demo_Convert_init -- give every bound expression a value before the form
// draws for the first time.
//
// The form is opened with DIALOG(..., $data) so it can be seeded with a sample
// chosen in the capability browser; everything else starts from a default.

If (Form.ready=True)
	return 
End if 
Form.ready:=True

If (String(Form.source)="")
	Form.source:="report_en.pdf"
End if 
If (String(Form.to)="")
	Form.to:="md"
End if 

Form.ocr:=True
Form.tables:=True
Form.textLayer:=False
Form.pages:=""
Form.chunker:="hierarchical"
Form.maxTokens:="256"
Form.tab:=1

Form.busy:=False
Form.jobId:=""
Form.startedAt:=0
Form.cachePath:=""
Form.cacheMs:=0

Form.status:="idle"
Form.timing:="Nothing has been converted yet."
Form.markdown:="Choose a sample, a target format, then Convert.\r\rThe conversion runs in a worker: this window stays usable, and the tab fills in when the result arrives."
Form.jsonText:=""
Form.chunkText:=""
Form.envelope:=""
Form.chunks:=New collection

Form.docling:=cs.docling.Docling.new()

OBJECT SET ENABLED(*; "btnCancel"; False)
OBJECT SET ENABLED(*; "btnReuse"; True)
