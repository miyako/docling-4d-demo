// Demo_SelfTest -- the acceptance run, headless.
//
//     tool4d --dataless --skip-onstartup --startup-method=Demo_SelfTest \
//            --project="Project/docling-4d-demo"
//
// It converts every sample, walks the four output formats, proves that a .dclx
// cache reproduces the direct result, runs all nine error cases through the
// same code the Errors form uses, and reads back a form title in both
// languages. The report lands in output/selftest.json; the exit code is the
// number of failed checks.

#DECLARE()

var $checks : Collection
var $docling : cs.docling.Docling
var $capabilities; $report; $check : Object
var $samples : Collection
var $reportFolder : 4D.Folder
var $reportFile : 4D.File
var $sample; $row : Object
var $folder; $scratch : 4D.Folder
var $file; $output : 4D.File
var $result; $payload; $options : Object
var $failures; $i : Integer
var $started : Integer
var $text; $language; $title : Text
var $paths; $produced : Collection

$checks:=New collection
$started:=Milliseconds
$folder:=Folder("/RESOURCES/samples")

// MARK: - capabilities

$docling:=cs.docling.Docling.new()
$capabilities:=$docling.capabilities()
Demo_SelfTest_add($checks; "capabilities()"; Bool($capabilities.ok); \
	($capabilities.ok) ? ("component "+String($capabilities.value.componentVersion)+\
	" · Docling "+String($capabilities.value.upstreamVersion)) : String($capabilities.error.code))
If ($capabilities.ok)
	Demo_SelfTest_add($checks; "input format count"; \
		($capabilities.value.inputFormats.length>150); \
		String($capabilities.value.inputFormats.length)+" formats")
	Demo_SelfTest_add($checks; "excluded formats"; \
		($capabilities.value.excludedInputFormats.length>0); \
		cs.DemoKit.me.joinText($capabilities.value.excludedInputFormats))
End if 

// MARK: - every sample, to Markdown

$samples:=cs.DemoKit.me.samples()
For each ($sample; $samples)
	$file:=$folder.file(String($sample.file))
	Demo_SelfTest_add($checks; "sample exists · "+String($sample.file); $file.exists; cs.DemoKit.me.bytes($file.size))
	If (Not($file.exists))
		continue 
	End if 
	$result:=$docling.convertFile($file; New object("to"; "md"))
	Demo_SelfTest_add($checks; "convert · "+String($sample.file); Bool($result.ok); \
		($result.ok) ? (cs.DemoKit.me.ms($result.meta.durationMs)+" · "+\
		cs.DemoKit.me.bytes(Length(String($result.value)))) : String($result.error.code))
End for each 

// MARK: - the four output formats

$file:=$folder.file("report_en.pdf")
For each ($text; New collection("md"; "json"; "chunks"; "dclx"))
	$result:=$docling.convertFile($file; New object("to"; $text))
	$payload:=cs.DemoKit.me.pack($result)
	Demo_SelfTest_add($checks; "format · "+$text; \
		(Bool($result.ok) & ($payload.format=$text)); \
		cs.DemoKit.me.ms($result.meta.durationMs)+" · kind "+String($payload.kind))
End for each 

// MARK: - text layer only is the fast path

$result:=$docling.convertFile($file; New object("to"; "md"; "textLayerOnly"; True))
Demo_SelfTest_add($checks; "textLayerOnly"; Bool($result.ok); cs.DemoKit.me.ms($result.meta.durationMs))

// MARK: - the .dclx round trip

$result:=$docling.convertFile($file; New object("to"; "md"))
$text:=($result.ok) ? String($result.value) : ""
$output:=Null
$options:=New object("to"; "dclx"; "output"; "file")
$result:=$docling.convertFile($file; $options)
If (Bool($result.ok))
	$output:=$result.value
	Demo_SelfTest_add($checks; "dclx file"; $output.exists; cs.DemoKit.me.bytes($output.size))
	$result:=$docling.convertFile($output; New object("to"; "md"))
	Demo_SelfTest_add($checks; "dclx → markdown"; Bool($result.ok); \
		($result.ok) ? cs.DemoKit.me.bytes(Length(String($result.value))) : String($result.error.code))
	If ($result.ok)
		Demo_SelfTest_add($checks; "cache reproduces the direct result"; \
			(String($result.value)=$text); "identical text")
	End if 
	// The component keeps an output File returned without a destination: the
	// folder belongs to the caller and would leak without this.
	If ($output.parent.parent.exists)
		$output.parent.parent.delete(Delete with contents)
	End if 
Else 
	Demo_SelfTest_add($checks; "dclx file"; False; String($result.error.code))
End if 

// MARK: - convertBatch

$scratch:=Folder(Temporary folder; fk platform path).folder("docling-demo-selftest")
$scratch.create()
$paths:=New collection( \
	$folder.file("report_en.pdf"); \
	$folder.file("spec.docx"); \
	$folder.file("sales.xlsx"))
$result:=$docling.convertBatch($paths; New object( \
	"to"; "md"; "output"; "file"; "destination"; $scratch; "overwrite"; True))
If (Bool($result.ok))
	$produced:=$result.value
	$i:=0
	// convertBatch returns one {input; output} pair per document, with the
	// output as a 4D.File -- so the file system is the assertion, not a flag.
	For each ($row; $produced)
		If ($row.output.exists)
			$i:=$i+1
		End if 
	End for each 
	Demo_SelfTest_add($checks; "convertBatch"; ($i=3); String($i)+" of 3 documents written")
Else 
	Demo_SelfTest_add($checks; "convertBatch"; False; String($result.error.code))
End if 
$scratch.delete(Delete with contents)

// MARK: - the nine error cases

For each ($row; cs.DemoKit.me.errorCases())
	$result:=Demo_Errors_invoke($docling; String($row.id))
	Demo_SelfTest_add($checks; "error · "+String($row.id); \
		((Bool($result.ok)=False) & (String($result.error.code)=String($row.code))); \
		String($result.error.code))
End for each 

// MARK: - the asynchronous callback, in a worker

Use (Storage)
	Storage.demo_probe:=New shared object("done"; False; "ok"; False; "kind"; ""; "ms"; 0)
End use 
$result:=$docling.convertAsync($file; New object("to"; "md"); Formula(Demo_SelfTest_asyncDone($1)))
If (Bool($result.ok))
	For ($i; 1; 600)
		$payload:=Storage.demo_probe
		Use ($payload)
			If ($payload.done)
				$i:=601
			End if 
		End use 
		If ($i<601)
			DELAY PROCESS(Current process; 5)
		End if 
	End for 
	$payload:=Storage.demo_probe
	Use ($payload)
		Demo_SelfTest_add($checks; "convertAsync callback"; Bool($payload.ok); \
			String($payload.kind)+" · "+String($payload.ms)+" ms")
	End use 
Else 
	Demo_SelfTest_add($checks; "convertAsync callback"; False; String($result.error.code))
End if 
Use (Storage)
	Storage.demo_probe:=Null
End use 

// MARK: - XLIFF: the same object, two languages

// Localized string is the runtime half of the check: it reads the same XLIFF
// the ':xliff:' references in the form JSON read. (OBJECT Get title after a
// headless FORM LOAD hands back the raw ":xliff:ID" -- resolution happens when
// the form is drawn, so the test asserts on the lookup, not on the object.)
For each ($language; New collection("en"; "ja"))
	SET DATABASE LOCALIZATION($language)
	$text:=Localized string("Launcher_Sub")
	Demo_SelfTest_add($checks; "Localized string · "+$language; ($text#""); $text)
	Demo_SelfTest_add($checks; "no raw ID · "+$language; (Position(":xliff:"; $text)=0); "clean")
End for each 
SET DATABASE LOCALIZATION("en")
$text:=Localized string("Launcher_Sub")
Demo_SelfTest_add($checks; "language switch is visible"; ($text#""); "back to en: "+$text)

// MARK: - report

$failures:=0
For each ($check; $checks)
	If (Bool($check.ok)=False)
		$failures:=$failures+1
	End if 
End for each 

$report:=New object( \
	"generated"; Timestamp; \
	"durationMs"; Milliseconds-$started; \
	"checks"; $checks.length; \
	"failures"; $failures; \
	"results"; $checks)
$reportFolder:=Folder(Get 4D folder(Database folder); fk platform path).folder("output")
$reportFolder.create()
$reportFile:=$reportFolder.file("selftest.json")
$reportFile.setText(JSON Stringify($report; *))

LOG EVENT(Into system standard outputs; "self-test: "+String($checks.length)+" checks, "+\
	String($failures)+" failure(s), "+String(Milliseconds-$started)+" ms")
For each ($check; $checks)
	If (Bool($check.ok)=False)
		LOG EVENT(Into system standard outputs; "FAIL "+String($check.name)+" · "+String($check.detail))
	End if 
End for each 

If ($failures>0)
	// A non-zero exit code makes the run fail in CI without parsing the report.
	QUIT 4D($failures)
End if 
