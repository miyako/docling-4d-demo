// Demo_SelfTest_add -- append one line to the acceptance report.

#DECLARE($checks : Collection; $name : Text; $ok : Boolean; $detail : Text)

$checks.push(New object("name"; $name; "ok"; $ok; "detail"; $detail))
