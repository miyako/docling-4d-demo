// Demo_Errors_runCase -- run the selected case and print what came back.

#DECLARE($caseId : Text)

var $sample : Object
var $expected : Text
var $started : Integer

$expected:=""
For each ($sample; cs.DemoKit.me.errorCases())
	If (String($sample.id)=$caseId)
		$expected:=String($sample.code)
	End if 
End for each 

$started:=Milliseconds
Demo_Errors_report($expected; Demo_Errors_invoke(Form.docling; $caseId))
Form.verdict:=Form.verdict+" · "+cs.DemoKit.me.ms(Milliseconds-$started)
