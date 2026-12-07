//%attributes = {}
// Demo_Errors_invoke -- run one documented failure and return its envelope.
//
// Deliberately Form-free: the Errors form and Demo_SelfTest both call this, so
// the nine cases that a reader sees in the window are the nine cases the
// acceptance run checks.

#DECLARE($docling : cs.docling.Docling; $caseId : Text)->$result : Object

var $samples; $scratch : 4D.Folder
var $job; $entry : Object
var $fake : 4D.File
var $settled : Boolean
var $tries : Integer

$samples:=Folder("/RESOURCES/samples")
$result:=New object("ok"; False; "error"; New object("code"; "unknown_case"; "message"; $caseId))
$entry:=Null
$settled:=False

Case of 
	: ($caseId="output")
		$result:=$docling.convertFile($samples.file("report_en.pdf"); New object("to"; "pdf"))
	: ($caseId="option")
		$result:=$docling.convertFile($samples.file("report_en.pdf"); New object("to"; "md"; "bogus"; True))
	: ($caseId="pages")
		$result:=$docling.convertFile($samples.file("report_en.pdf"); New object("to"; "md"; "pages"; "9-3"))
	: ($caseId="missing")
		$result:=$docling.convertFile($samples.file("no-such-document.pdf"); New object("to"; "md"))
	: ($caseId="filename")
		$result:=$docling.convertText("Hello docling"; ""; New object("to"; "md"))
	: ($caseId="destination")
		$result:=$docling.convertFile($samples.file("report_en.pdf"); \
			New object("to"; "md"; "output"; "file"; \
			"destination"; $samples.folder("nowhere").file("out.md")))
	: ($caseId="video")
		// The extension is checked by the engine, so the file has to exist.
		$scratch:=Folder(Temporary folder; fk platform path).folder("docling-demo-errors")
		$scratch.create()
		$fake:=$scratch.file("movie.mp4")
		$fake.setText("not a movie")
		$result:=$docling.convertFile($fake; New object("to"; "md"))
	: ($caseId="timeout")
		$result:=$docling.convertFile($samples.file("report_ja.pdf"); \
			New object("to"; "md"; "timeoutMs"; 1))
	: ($caseId="cancel")
		// Cancellation only exists on the asynchronous path. The callback needs
		// no handler here; the job registry is what this case reports on.
		$job:=$docling.convertAsync($samples.file("report_ja.pdf"); \
			New object("to"; "json"); Formula(0))
		If (Bool($job.ok)=False)
			$result:=$job
		Else 
			$docling.cancel(String($job.jobId))
			For ($tries; 1; 4)
				$entry:=Null
				For each ($entry; $docling.jobs())
					If (String($entry.jobId)=String($job.jobId))
						If ((String($entry.status)="cancelled") | (String($entry.status)="succeeded") | (String($entry.status)="failed"))
							$settled:=True
						End if 
					End if 
				End for each 
				If ($settled=True)
					$tries:=401
				Else 
					DELAY PROCESS(Current process; 0)
				End if 
			End for 
			$result:=New object(\
				"ok"; False; \
				"job"; $entry; \
				"error"; New object(\
				"code"; ($entry=Null) ? "cancelled" : String($entry.status); \
				"message"; "cancel() on job "+String($job.jobId)))
		End if 
End case 
