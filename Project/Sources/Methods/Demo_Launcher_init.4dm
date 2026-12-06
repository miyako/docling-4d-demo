// Demo_Launcher_init -- fill the launcher's status line from the engine.
//
// capabilities() starts the adapter binary and asks it what it can do; it is
// the one call that answers "what will this build actually accept" without
// guessing from the documentation.

var $docling : cs.docling.Docling
var $job; $value : Object
var $text : Text

If (Form.status#Null)
	return 
End if 

Form.lang:=cs.DemoKit.me.currentLanguage()

$docling:=cs.docling.Docling.new()
$job:=$docling.capabilities()

If (Not($job.ok))
	Form.status:="capabilities() failed: "+String($job.error.code)
	return 
End if 

$value:=$job.value
$text:="docling-4d "+String($value.componentVersion)+" · Docling "+String($value.upstreamVersion)
$text:=$text+" · "+String($value.platform.os)+" "+String($value.platform.arch)
$text:=$text+" · "+String($value.inputFormats.length)+" input formats"
Form.status:=$text
