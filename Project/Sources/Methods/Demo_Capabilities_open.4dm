// Demo_Capabilities_open -- open Convert, preselecting a sample whose file
// extension matches the selected format when there is one.

var $picked; $ext : Text
var $sample : Object
var $name : Text
var $dot : Integer

$picked:=""
$ext:=""
If (Value type(Form.currentFormat)=Is object)
	$ext:=String(Form.currentFormat.name)
End if 

If ($ext#"")
	For each ($sample; cs.DemoKit.me.samples())
		$name:=String($sample.file)
		$dot:=Position("."; $name; *)
		If (($dot>0) & ($dot<Length($name)))
			If (Lowercase(Substring($name; $dot+1))=$ext)
				$picked:=$name
			End if 
		End if 
	End for each 
End if 

Demo_OpenForm("Demo_Convert"; New object("source"; $picked))
