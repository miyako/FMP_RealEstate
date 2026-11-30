// SeedIfNeeded — seeds the sample data when the data file is empty.
// Idempotent: does nothing when Settings already holds a row.
// Source of truth: fm/不動産管理.fmp12 dumped with tools/4dfmp12/fmp2json
// (text preserved verbatim, including the U+3000 ideographic space in 契約名 "富士山工房　2023"
// and in 振込先 "イオン銀行　本店").
#DECLARE($params : Object)

var $settings : 4D.Entity

$settings:=ds.Settings.all().first()
If ($settings#Null)
	return
End if

SeedSampleData()
