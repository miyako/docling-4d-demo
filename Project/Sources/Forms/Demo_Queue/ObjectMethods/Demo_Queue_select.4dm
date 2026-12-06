If ((FORM Event.code=On Selection Change) | (FORM Event.code=On Clicked))
	OBJECT SET ENABLED(*; "btnCancel"; (Value type(Form.currentJob)=Is object))
End if 
