If (FORM Event.code=On Clicked)
	If (Value type(Form.currentCase)#Is object)
		Form.verdict:="select a case first"
		return 
	End if 
	Demo_Errors_runCase(String(Form.currentCase.id))
End if 
