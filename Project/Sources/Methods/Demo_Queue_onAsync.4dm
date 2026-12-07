//%attributes = {}
// Demo_Queue_onAsync -- one row finished. The token carries the row number, so
// four callbacks can share one handler without guessing the order.

#DECLARE($payload : Object)

var $index : Integer
var $row : Object
var $done : Integer
var $status : Text

$index:=Num(String($payload.token))
If (($index<1) || ($index>Form.jobs.length))
	return 
End if 

$row:=Form.jobs[$index-1]

If (Bool($payload.ok)=True)
	$row.status:="done"
	$row.ms:=cs.DemoKit.me.ms($payload.ms)
	Case of 
		: (String($payload.format)="md")
			$row.note:=cs.DemoKit.me.bytes(Length(String($payload.text)))+" of Markdown"
		: (String($payload.format)="json")
			$row.note:=cs.DemoKit.me.bytes(Length(String($payload.json)))+" of JSON"
		: (String($payload.format)="chunks")
			$row.note:=String(cs.DemoKit.me.chunkRows(String($payload.json)).length)+" chunks"
		Else 
			$row.note:=String($payload.format)
	End case 
Else 
	$status:=String($payload.code)
	$row.status:=($status="cancelled") ? "cancelled" : "failed"
	$row.ms:="-"
	$row.note:=$status+" · "+String($payload.message)
End if 

// The list box is bound to Form.jobs; assigning the collection back makes sure
// the row that changed is redrawn straight away.
Form.jobs:=Form.jobs

$done:=0
For each ($row; Form.jobs)
	$status:=String($row.status)
	If (($status="done") | ($status="failed") | ($status="cancelled") | ($status="refused"))
		$done:=$done+1
	End if 
End for each 

If ($done=Form.jobs.length)
	Form.busy:=False
	Form.status:="all "+String($done)+" jobs settled"
	Form.log:="The Ms column does not add up to the wall clock: one active conversion per instance, so the workers queue."
Else 
	Form.status:=String($done)+" of "+String(Form.jobs.length)+" settled"
End if 
