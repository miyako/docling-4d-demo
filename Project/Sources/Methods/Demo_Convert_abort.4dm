// Demo_Convert_abort -- put the form back in the idle state after a refusal.

#DECLARE($code : Text; $message : Text)

Form.busy:=False
Form.status:="refused"
Form.timing:=$code+" · "+$message
OBJECT SET ENABLED(*; "btnRun"; True)
OBJECT SET ENABLED(*; "btnReuse"; True)
OBJECT SET ENABLED(*; "btnCancel"; False)
