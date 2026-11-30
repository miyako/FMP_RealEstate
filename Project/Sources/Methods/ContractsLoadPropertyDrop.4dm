// ContractsLoadPropertyDrop — fills the property picker (object-based dropdown).
#DECLARE($params : Object)

var $sel : cs.PropertiesSelection
var $e : cs.PropertiesEntity

Form.propertyDrop:=New object
Form.propertyDrop.values:=New collection()
Form.propertyIDs:=New collection()
$sel:=ds.Properties.all().orderBy("ID asc")
For each ($e; $sel)
	Form.propertyDrop.values.push(NzText($e.name))
	Form.propertyIDs.push($e.ID)
End for each
Form.propertyDrop.index:=-1
