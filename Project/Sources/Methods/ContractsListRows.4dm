// ContractsListRows — rows for the contract list box; optional live filter on
// contract name, property name and customer name.
#DECLARE($search : Text) -> $rows : Collection

var $sel : cs.ContractsSelection
var $e : cs.ContractsEntity

If ($search="")
	$sel:=ds.Contracts.all()
Else
	$sel:=ds.Contracts.query("name = :1 || property.name = :1 || contractCustomer.name = :1"; "@"+$search+"@")
End if
$sel:=$sel.orderBy("ID asc")

$rows:=New collection()
For each ($e; $sel)
	$rows.push(New object("ID"; $e.ID; "name"; NzText($e.name); "propertyName"; NzText($e.property.name); "startDate"; FormatDateShort($e.startDate); "endDate"; FormatDateShort($e.endDate); "remainingDays"; String($e.remainingDays)+"日"))
End for each
