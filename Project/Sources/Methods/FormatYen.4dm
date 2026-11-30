// FormatYen — formats a longint as a yen amount, e.g. 198000 → "¥198,000".
#DECLARE($amount : Integer) -> $text : Text

$text:="¥"+String($amount; "###,##0")
