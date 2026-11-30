// CustomersListRows — rows for the customer list box; optional live filter on
// name, zip, phone and address.
#DECLARE($search : Text) -> $rows : Collection

var $sel : cs.CustomersSelection
var $e : cs.CustomersEntity

If ($search="")
	$sel:=ds.Customers.all()
Else
	$sel:=ds.Customers.query("name = :1 || zip = :1 || phone = :1 || address = :1"; "@"+$search+"@")
End if
$sel:=$sel.orderBy("ID asc")

$rows:=New collection()
For each ($e; $sel)
	$rows.push(New object("ID"; $e.ID; "name"; NzText($e.name); "zip"; NzText($e.zip); "phone"; NzText($e.phone); "propertyCount"; $e.properties.length))
End for each
