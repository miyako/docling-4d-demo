//%attributes = {}
// Demo_Convert_onAsync -- the result arrived, delivered by CALL FORM into this
// form's process, so Form and the form objects can be updated directly.

#DECLARE($payload : Object)

var $rows : Collection
var $text : Text

Form.busy:=False
Form.envelope:=String($payload.envelope)
OBJECT SET ENABLED(*; "btnRun"; True)
OBJECT SET ENABLED(*; "btnReuse"; True)
OBJECT SET ENABLED(*; "btnCancel"; False)

If (Bool($payload.ok)=False)
	Form.status:="failed"
	Form.timing:=String($payload.code)+" · "+String($payload.message)
	return 
End if 

Form.status:="done"

Case of 
	: (String($payload.format)="md")
		FORM GOTO PAGE(2)
		Form.markdown:=String($payload.text)
		$text:=cs.DemoKit.me.ms($payload.ms)+" · Markdown · "+cs.DemoKit.me.bytes(Length(Form.markdown))+" of text"
	: (String($payload.format)="json")
		FORM GOTO PAGE(3)
		Form.jsonText:=cs.DemoKit.me.prettyJson(String($payload.json))
		$text:=cs.DemoKit.me.ms($payload.ms)+" · DoclingDocument · "+cs.DemoKit.me.bytes(Length(String($payload.json)))+" of JSON"
	: (String($payload.format)="chunks")
		FORM GOTO PAGE(4)
		$rows:=cs.DemoKit.me.chunkRows(String($payload.json))
		Form.chunks:=$rows
		Form.chunkText:="Select a chunk row to read it."
		$text:=cs.DemoKit.me.ms($payload.ms)+" · "+String($rows.length)+" chunks"
	Else 
		FORM GOTO PAGE(1)
		$text:=cs.DemoKit.me.ms($payload.ms)+" · "+String($payload.format)
End case 

If (Form.cacheMs>0)
	$text:=$text+" · from a .dclx cache built in "+cs.DemoKit.me.ms(Form.cacheMs)
End if 
Form.timing:=$text
