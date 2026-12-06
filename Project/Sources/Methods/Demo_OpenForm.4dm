// Demo_OpenForm -- open one of the child forms in this process.
//
// Each form is a singleton: opening it twice replaces the first window instead
// of stacking a duplicate, so "Open a sample in Convert" from the capability
// browser always shows the sample that was just selected.
//
// The window is opened before the previous one is closed: closing the dialog
// whose object method is still executing (-9909 territory) is the case worth
// avoiding, and a non-blocking DIALOG may be opened from inside another one.

#DECLARE($formName : Text; $data : Object) -> $window : Integer

var $registry : Object
var $existing : Integer
var $windows : Integer
var $i : Integer
var $alive : Boolean
ARRAY LONGINT($windowList; 0)

$window:=0
If ($formName="")
	return 0
End if 

If (Storage.demo_windows=Null)
	Use (Storage)
		Storage.demo_windows:=New shared object
	End use 
End if 
$registry:=Storage.demo_windows

Use ($registry)
	$existing:=Num($registry[$formName])
End use 

// A reference kept in Storage can outlive the window the user closed with the
// close box, and 4D recycles window numbers: only close what WINDOW LIST says
// is still there, and still shows this form's window.
$alive:=False
If ($existing#0)
	WINDOW LIST($windowList)
	$windows:=Size of array($windowList)
	For ($i; 1; $windows)
		If ($windowList{$i}=$existing)
			$alive:=True
		End if 
	End for 
End if 

$window:=Open form window($formName; Plain form window; Horizontally centered; Vertically centered)
DIALOG($formName; ($data=Null) ? New object : $data; *)

Use ($registry)
	$registry[$formName]:=$window
End use 

If ($alive & ($existing#$window))
	CLOSE WINDOW($existing)
End if 
