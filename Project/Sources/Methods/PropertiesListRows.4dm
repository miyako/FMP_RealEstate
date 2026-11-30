// PropertiesListRows — rows for the property list box; optional live filter on
// name, form and address.
#DECLARE($search : Text) -> $rows : Collection

var $sel : cs.PropertiesSelection
var $e : cs.PropertiesEntity

If ($search="")
	$sel:=ds.Properties.all()
Else
	$sel:=ds.Properties.query("name = :1 || propertyForm = :1 || address = :1 || tenantName = :1"; "@"+$search+"@")
End if
$sel:=$sel.orderBy("ID asc")

$rows:=New collection()
For each ($e; $sel)
	$rows.push(New object("ID"; $e.ID; "name"; NzText($e.name); "propertyForm"; NzText($e.propertyForm); "address"; NzText($e.address); "customerName"; NzText($e.customer.name)))
End for each
