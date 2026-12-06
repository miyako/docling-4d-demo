// Demo_AsyncDone -- the callback every convertAsync call in the demo shares.
//
// A conversion callback runs in the job's worker, not in the form's process
// (docling-4d documentation, "Asynchronous semantics"), so it may only touch
// local values and hand the result over with CALL FORM. The payload is reduced
// to plain values first: a Blob or a 4D.File reference cannot cross a process
// boundary ([-10721] "Not supported value type in a shared object").

#DECLARE($window : Integer; $method : Text; $token : Text; $result : Object)

var $payload : Object

$payload:=cs.DemoKit.me.pack($result)
$payload.token:=$token

If ($window=0)
	return 
End if 

Try
	CALL FORM($window; $method; $payload)
Catch
	// The window was closed while the job was running: the result is dropped.
	// docling-4d still finishes the job and releases its worker.
End try 
