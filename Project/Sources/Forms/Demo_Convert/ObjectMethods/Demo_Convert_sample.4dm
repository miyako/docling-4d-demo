If (FORM Event.code=On Data Change)
	Form.timing:="Sample switched to "+String(Form.source)+"."
	Form.status:="idle"
End if 
