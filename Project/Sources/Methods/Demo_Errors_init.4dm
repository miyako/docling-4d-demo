//%attributes = {}
// Demo_Errors_init -- the interesting failures, one row each.

If (Form.ready=True)
	return 
End if 
Form.ready:=True

Form.cases:=cs.DemoKit.me.errorCases()
Form.detail:="Pick a case on the left and press Run."
Form.verdict:=""
Form.docling:=cs.docling.Docling.new()

OBJECT SET ENABLED(*; "btnRun"; False)