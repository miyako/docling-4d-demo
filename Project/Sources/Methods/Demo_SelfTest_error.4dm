// Demo_SelfTest_error -- ON ERR CALL handler: report the exact line that broke.

#DECLARE($error : Object; $method : Text; $line : Integer)

LOG EVENT(Into system standard outputs; "ERROR ["+String($error.errorNumber)+"] "+String($error.description)+" in "+$method+":"+String($line))
QUIT 4D(1)
