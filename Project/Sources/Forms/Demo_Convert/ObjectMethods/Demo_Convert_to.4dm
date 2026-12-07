If (FORM Event.code=On Data Change)
	Form.status:="idle"
	Case of 
		: (String(Form.to.currentValue)="chunks")
			Form.timing:="Chunks are Markdown fragments grouped by structure: hierarchical keeps the heading tree, hybrid re-splits long sections at a token budget."
		: (String(Form.to.currentValue)="dclx")
			Form.timing:="DCLX is the cache format: convert once, then feed the .dclx back instead of the original."
		: (String(Form.to.currentValue)="json")
			Form.timing:="JSON is the DoclingDocument itself: body, furniture, tables and pictures in one object."
		Else 
			Form.timing:="Markdown is the flat rendering, with tables as pipe tables."
	End case 
End if 
