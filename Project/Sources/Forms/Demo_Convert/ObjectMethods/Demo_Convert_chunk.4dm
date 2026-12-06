If (FORM Event.code=On Selection Change)
	If (Value type(Form.currentChunk)=Is object)
		Form.chunkText:=String(Form.currentChunk.text)
	End if 
End if 
