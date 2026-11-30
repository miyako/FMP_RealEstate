Class extends Entity
// CustomersEntity — computed attribute for the FileMaker unstored calculation
// 顧客：物件：契約数 shown on the customer screen (number of properties).

Function get propertyCount -> $count : Integer

$count:=This.properties.length
