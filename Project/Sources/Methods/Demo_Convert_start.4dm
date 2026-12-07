//%attributes = {}
// Demo_Convert_start -- launch one asynchronous conversion.
//
// $reuse runs the two-step cache path instead: convert to .dclx once, then
// convert that .dclx to the selected format. The second step skips layout and
// OCR entirely, which is the difference worth showing.

#DECLARE($reuse : Boolean)

var $file : 4D.File
var $options; $job : Object
var $window : Integer

If (Form.busy=True)
	return 
End if 

$file:=Folder("/RESOURCES/samples").file(Form.source.currentValue)
If (Not($file.exists))
	Form.status:="no sample"
	Form.timing:="Resources/samples/"+Form.source.currentValue+" is missing."
	return 
End if 

Form.busy:=True
Form.cachePath:=""
Form.cacheMs:=0
Form.status:=($reuse=True) ? "caching…" : "running…"
Form.timing:="The conversion runs in a worker; this form keeps processing events."
OBJECT SET ENABLED(*; "btnRun"; False)
OBJECT SET ENABLED(*; "btnReuse"; False)
OBJECT SET ENABLED(*; "btnCancel"; True)

$window:=Current form window

If ($reuse=True)
	// Step one: a cache file. output "file" asks docling-4d for a 4D.File in a
	// temporary folder that the caller owns, so nothing has to be cleaned up
	// here; onCache deletes it after step two.
	$options:=New object("to"; "dclx"; "output"; "file")
	$job:=Form.docling.convertAsync($file; $options; Formula(Demo_AsyncDone($window; "Demo_Convert_onCache"; ""; $1)))
Else 
	$job:=Form.docling.convertAsync($file; Demo_Convert_options; Formula(Demo_AsyncDone($window; "Demo_Convert_onAsync"; ""; $1)))
End if 

If (Bool($job.ok)=False)
	Demo_Convert_abort(String($job.error.code); String($job.error.message))
	return 
End if 
Form.jobId:=String($job.jobId)
Form.startedAt:=Milliseconds
