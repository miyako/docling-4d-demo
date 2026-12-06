// Demo_Queue_fill -- submit four conversions in a row.
//
// convertAsync returns immediately with a job id. The four jobs queue inside
// docling-4d (one active conversion per instance, first in first out) and the
// rows fill in one by one instead of all at once, while this window keeps
// processing events.

var $plan : Collection
var $item; $row; $job : Object
var $folder : 4D.Folder
var $window; $seq : Integer

If (Form.busy=True)
	return 
End if 

$window:=Current form window
$folder:=Folder("/RESOURCES/samples")
$plan:=New collection
$plan.push(New object("file"; "scan_en.png"; "to"; "md"; "why"; "picture, full OCR"))
$plan.push(New object("file"; "report_en.pdf"; "to"; "md"; "why"; "two pages, one table"))
$plan.push(New object("file"; "report_ja.pdf"; "to"; "chunks"; "why"; "CJK text layer"))
$plan.push(New object("file"; "spec.docx"; "to"; "json"; "why"; "Word, headings"))

Form.jobs:=New collection
Form.log:=""
Form.busy:=True
Form.status:="queueing…"
$seq:=0

For each ($item; $plan)
	$seq:=$seq+1
	$row:=New object( \
		"seq"; String($seq); \
		"source"; String($item.file); \
		"to"; String($item.to); \
		"status"; "queued"; \
		"ms"; ""; \
		"note"; String($item.why); \
		"jobId"; "")
	Form.jobs.push($row)
	$job:=Form.docling.convertAsync($folder.file(String($item.file)); \
		New object("to"; String($item.to)); \
		Formula(Demo_AsyncDone($window; "Demo_Queue_onAsync"; String($seq); $1)))
	If (Bool($job.ok)=True)
		$row.status:="waiting"
		$row.jobId:=String($job.jobId)
		$row.note:=$row.note+" · job "+Substring(String($job.jobId); 1; 8)
	Else 
		$row.status:="refused"
		$row.note:=String($job.error.code)
	End if 
End for each 

Form.status:=String($seq)+" jobs submitted · one worker each, one active conversion at a time"
Form.log:="convertAsync returned immediately for every file. Watch the Status and Ms columns: each worker reports back on its own."
