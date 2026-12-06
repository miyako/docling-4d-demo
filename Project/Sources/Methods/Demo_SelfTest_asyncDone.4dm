// Demo_SelfTest_asyncDone -- runs in the job's worker, like every real callback.
//
// This is the part of the demo that cannot be checked from a script: the
// callback has to reach a *shared* object and call a *shared singleton* from a
// process that is not the one that started the job.

#DECLARE($result : Object)

var $flag; $packed : Object

$packed:=cs.DemoKit.me.pack($result)
$flag:=Storage.demo_probe
Use ($flag)
	$flag.done:=True
	$flag.ok:=Bool($result.ok)
	$flag.kind:=String($packed.kind)
	$flag.ms:=Num($packed.ms)
End use 
