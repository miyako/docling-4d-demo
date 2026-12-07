//%attributes = {}
// Demo_Convert_options -- the docling-4d option object the form describes.
//
// Only keys the user actually changed are sent. docling-4d validates every key
// and answers invalid_options for anything it does not know, so a typo here
// shows up as a visible error envelope rather than a silently ignored option.

#DECLARE()->$options : Object

var $tokens : Integer

$options:=New object("to"; Form.to.currentValue)

If (Form.ocr=False)
	$options.ocr:=False
End if 
If (Form.tables=False)
	$options.tableFormer:=False
End if 
If (Form.textLayer=True)
	// Text layer only skips the layout model and OCR: the same PDF in a
	// fraction of the time, and a much poorer document.
	$options.textLayerOnly:=True
End if 
If (String(Form.pages)#"")
	$options.pages:=String(Form.pages)
End if 
If (Form.to.currentValue="chunks")
	$options.chunker:=Form.chunker
	If (Form.chunker="hybrid")
		$tokens:=Num(Form.maxTokens)
		If ($tokens<16)
			$tokens:=256
		End if 
		$options.chunkMaxTokens:=$tokens
	End if 
End if 
