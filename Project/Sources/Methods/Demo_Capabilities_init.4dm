// Demo_Capabilities_init -- read the capability report once and unpack it.
//
// Everything on this form comes from one capabilities() call: the counts, the
// format table, the excluded list and the resource state. Nothing is hard
// coded, so a component update changes the numbers without changing the demo.

var $docling : cs.docling.Docling
var $job; $value; $flag; $item : Object
var $text : Text
var $i; $n : Integer

If (Form.ready=True)
	return 
End if 
Form.ready:=True
Form.statFormatsLabel:=cs.DemoKit.me.localised("Caps_Formats"; "Input formats")
Form.statOutputsLabel:=cs.DemoKit.me.localised("Caps_Outputs"; "Output formats")
Form.statFeaturesLabel:=cs.DemoKit.me.localised("Caps_Features"; "Features")
Form.statUpstreamLabel:=cs.DemoKit.me.localised("Caps_Upstream"; "Docling")
Form.search:=""
Form.countLine:=""
Form.excluded:=""
Form.resources:=""
Form.features:=""
Form.statFormats:="-"
Form.statOutputs:="-"
Form.statFeatures:="-"
Form.statUpstream:="-"
Form.headline:="reading capabilities()…"

$docling:=cs.docling.Docling.new()
$job:=$docling.capabilities()

If (Not($job.ok))
	Form.headline:="capabilities() failed: "+String($job.error.code)+" · "+String($job.error.message)
	return 
End if 

$value:=$job.value

Form.allFormats:=cs.DemoKit.me.formatRows($value)
Form.formats:=Form.allFormats
Form.countLine:=String(Form.formats.length)+" accepted"
Form.statFormats:=String($value.inputFormats.length)
Form.statOutputs:=String($value.outputFormats.length)
Form.statUpstream:=String($value.upstreamVersion)

$n:=0
For each ($item; OB Entries($value.features))
	If (Bool($item.value)=True)
		$n:=$n+1
	End if 
End for each 
Form.statFeatures:=String($n)

Form.headline:="component "+String($value.componentVersion)+" · target "+String($value.target)+" · Docling "+String($value.upstreamVersion)
Form.excluded:=cs.DemoKit.me.joinText($value.excludedInputFormats)

$text:="engine: "+cs.DemoKit.me.yesNo($value.resources.engine)
$text:=$text+"\rmodels: "+String($value.resources.models.snapshot)
$text:=$text+"\r  complete: "+cs.DemoKit.me.yesNo($value.resources.models.complete)
$text:=$text+"\r  missing: "+cs.DemoKit.me.joinText($value.resources.models.missing)
$text:=$text+"\rtokenizer: "+cs.DemoKit.me.yesNo($value.resources.tokenizer)
$text:=$text+"\ronnxruntime: present "+cs.DemoKit.me.yesNo($value.resources.onnxRuntime.present)
Form.resources:=$text

$text:=""
For each ($item; OB Entries($value.features))
	If (Bool($item.value)=True)
		$text:=($text="") ? String($item.key) : ($text+" · "+String($item.key))
	End if 
End for each 
Form.features:=$text
