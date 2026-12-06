// Demo_Queue_init -- empty queue, one Docling instance for the whole window.

If (Form.ready=True)
	return 
End if 
Form.ready:=True

Form.jobs:=New collection
Form.log:=""
Form.status:="idle"
Form.busy:=False
Form.docling:=cs.docling.Docling.new()

OBJECT SET ENABLED(*; "btnCancel"; False)
