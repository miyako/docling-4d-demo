// convertBatch is the synchronous sibling: one call, several files, one
// process. It is fast enough to run on the click (measured ~125 ms for two
// documents), which is exactly why it does not need the job machinery.

var $files; $produced : Collection
var $folder; $dest : 4D.Folder
var $options; $result; $item : Object
var $started; $ms : Integer
var $text : Text

If (FORM Event.code=On Clicked)
	If (Form.busy=True)
		Form.log:="Let the queued jobs finish first."
		return 
	End if 
	
	$folder:=Folder("/RESOURCES/samples")
	$files:=New collection(\
		$folder.file("report_en.pdf"); \
		$folder.file("spec.docx"); \
		$folder.file("sales.xlsx"))
	
	// Batch output goes to a real folder: the input files are several, so the
	// component needs to know where to put the results.
	$dest:=Folder(Temporary folder; fk platform path).folder("docling-demo-batch")
	$dest.create()
	
	$options:=New object(\
		"to"; "md"; \
		"output"; "file"; \
		"destination"; $dest; \
		"overwrite"; True)
	
	$started:=Milliseconds
	$result:=Form.docling.convertBatch($files; $options)
	$ms:=Milliseconds-$started
	
	If (Bool($result.ok)=False)
		Form.log:="convertBatch failed · "+String($result.error.code)+" · "+String($result.error.message)
		return 
	End if 
	
	$produced:=$result.value
	$text:="convertBatch · "+String($produced.length)+" documents in "+cs.DemoKit.me.ms($ms)+" on this thread"
	For each ($item; $produced)
		$text:=$text+"\r"+String($item.input.path)+"  →  "+String($item.output.path)
	End for each 
	$text:=$text+"\r\r"+$dest.platformPath
	Form.log:=$text
	Form.status:="batch done"
End if 
