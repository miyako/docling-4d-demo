If (FORM Event.code=On Clicked)
	If (Form.busy=True)
		Form.docling.cancel(Form.jobId)
		Form.status:="cancelling…"
		Form.timing:="Cancelling job "+Form.jobId+" · the callback still arrives, with error.code = cancelled"
	End if 
End if 
