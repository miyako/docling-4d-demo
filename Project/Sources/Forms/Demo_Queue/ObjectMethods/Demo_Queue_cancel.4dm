// Cancel one job out of the four. The others are unaffected: every job has its
// own worker, and cancel() only marks that one.

var $row : Object
var $status : Text

If (FORM Event.code=On Clicked)
	If (Value type(Form.currentJob)#Is object)
		Form.log:="Select the row to cancel first."
		return 
	End if 
	$row:=Form.currentJob
	$status:=String($row.status)
	If (($status="done") | ($status="failed") | ($status="cancelled") | ($status="refused"))
		Form.log:="Row "+String($row.seq)+" already finished · nothing to cancel."
		return 
	End if 
	If (String($row.jobId)="")
		Form.log:="Row "+String($row.seq)+" never got a job id."
		return 
	End if 
	If (Form.docling.cancel(String($row.jobId))=True)
		$row.status:="cancelling"
		$row.note:="cancel() accepted"
		Form.jobs:=Form.jobs
		Form.log:="Cancelled row "+String($row.seq)+". The callback still arrives, with error.code = cancelled."
	Else 
		Form.log:="cancel() refused row "+String($row.seq)+" · the job may already be finishing."
	End if 
End if 
