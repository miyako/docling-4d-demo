// Demo_Errors_report -- put the envelope and the verdict on the form.

#DECLARE($expected : Text; $result : Object)

var $actual : Text

If (Value type($result)#Is object)
	Form.detail:="the call did not return an object"
	Form.verdict:="no envelope"
	return 
End if 

Try
	Form.detail:=JSON Stringify($result; *)
Catch
	Form.detail:="the envelope could not be serialised"
End try 

If (Bool($result.ok)=True)
	Form.verdict:="succeeded · expected "+$expected+" — the component accepted something it should not have"
	return 
End if 

$actual:=String($result.error.code)
If ($actual=$expected)
	Form.verdict:="error.code = "+$actual+" · matches the documented code"
Else 
	Form.verdict:="error.code = "+$actual+" · documented code is "+$expected
End if 
