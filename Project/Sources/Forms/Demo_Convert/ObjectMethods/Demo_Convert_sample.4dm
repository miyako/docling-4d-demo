If (FORM Event.code=On Data Change)
	Form.timing:="Sample switched to "+Form.source.currentValue+"."
	Form.status:="idle"
End if 
