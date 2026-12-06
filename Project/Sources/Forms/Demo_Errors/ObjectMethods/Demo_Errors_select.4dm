If ((FORM Event.code=On Selection Change) | (FORM Event.code=On Clicked))
	If (Value type(Form.currentCase)=Is object)
		Form.detail:=String(Form.currentCase.hint)
		Form.verdict:=""
	End if 
End if 
