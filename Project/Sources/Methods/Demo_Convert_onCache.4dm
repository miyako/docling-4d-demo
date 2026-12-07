//%attributes = {}
// Demo_Convert_onCache -- step one of the reuse path finished: a .dclx exists.
//
// The cache is a full DoclingDocument with everything the layout model
// produced. Converting from it is the "reprocess without re-analysing" trick:
// same document, no OCR, no table model.

#DECLARE($payload : Object)

var $file : 4D.File
var $job : Object
var $window : Integer

If (Bool($payload.ok)=False)
	Form.envelope:=String($payload.envelope)
	Demo_Convert_abort(String($payload.code); String($payload.message))
	return 
End if 

Form.cachePath:=String($payload.path)
Form.cacheMs:=Num($payload.ms)
Form.envelope:=String($payload.envelope)

If (Form.to.currentValue="dclx")
	// Nothing to convert to: report the cache itself.
	Form.busy:=False
	Form.status:="done"
	Form.timing:=cs.DemoKit.me.ms(Form.cacheMs)+" · "+cs.DemoKit.me.bytes($payload.bytes)+" of DCLX written to "+Form.cachePath
	OBJECT SET ENABLED(*; "btnRun"; True)
	OBJECT SET ENABLED(*; "btnReuse"; True)
	OBJECT SET ENABLED(*; "btnCancel"; False)
	return 
End if 

$file:=File(Form.cachePath; fk platform path)
If (Not($file.exists))
	Demo_Convert_abort("cache_missing"; "the .dclx file is gone")
	return 
End if 

Form.status:="reusing…"
$window:=Current form window
$job:=Form.docling.convertAsync($file; Demo_Convert_options; Formula(Demo_AsyncDone($window; "Demo_Convert_onAsync"; ""; $1)))
If (Bool($job.ok)=False)
	Demo_Convert_abort(String($job.error.code); String($job.error.message))
	return 
End if 
Form.jobId:=String($job.jobId)
