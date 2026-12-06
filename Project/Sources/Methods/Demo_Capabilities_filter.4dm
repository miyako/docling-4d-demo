// Demo_Capabilities_filter -- narrow the format table by a substring.
//
// 190 rows are too many to scan; the filter is a contains match on the
// extension, which is what a reader actually types.

var $needle : Text
var $row; $match : Object
var $matches : Collection

$needle:=Lowercase(Trim(String(Form.search)))
$matches:=New collection
For each ($row; Form.allFormats)
	If (($needle="") | (Position($needle; Lowercase(String($row.name)); *)#0))
		$matches.push($row)
	End if 
End for each 
Form.formats:=$matches
Form.countLine:=($needle="") ? String($matches.length)+" accepted" : (String($matches.length)+" of "+String(Form.allFormats.length))
