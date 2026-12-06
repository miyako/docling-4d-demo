Case of 
	: (FORM Event.code=On Load)
		Demo_Queue_init
	: (FORM Event.code=On Unload)
		If (Value type(Form.docling)=Is object)
			Form.docling.terminate(2000)
		End if 
End case 
