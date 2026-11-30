// CustomersNew — clears the detail pane for a new customer (saved by 保存).
#DECLARE($params : Object)

Form.selectedRow:=Null
CustomersLoadDetail(Null)
Form.d.isNew:=True
