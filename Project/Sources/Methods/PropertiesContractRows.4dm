// PropertiesContractRows — the 契約情報 tab of the property screen: the
// contracts of this property.
#DECLARE($propertyID : Variant) -> $rows : Collection

var $sel : cs.ContractsSelection
var $e : cs.ContractsEntity

If ($propertyID=Null)
	return New collection()
End if

$sel:=ds.Contracts.query("propertyID = :1"; $propertyID).orderBy("startDate desc")

$rows:=New collection()
For each ($e; $sel)
	$rows.push(New object("ID"; $e.ID; "name"; NzText($e.name); "startDate"; FormatDateShort($e.startDate); "endDate"; FormatDateShort($e.endDate); "rent"; FormatYen($e.rent); "remainingDays"; String($e.remainingDays)+"日"))
End for each
