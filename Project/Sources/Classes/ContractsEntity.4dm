Class extends Entity
// ContractsEntity — computed attribute for the FileMaker unstored calculation
// 契約：残り日数 (days from today until the contract ends; negative when expired).

Function get remainingDays -> $days : Integer

If (This.endDate=Null)
	$days:=0
Else
	$days:=This.endDate-Current date
End if
