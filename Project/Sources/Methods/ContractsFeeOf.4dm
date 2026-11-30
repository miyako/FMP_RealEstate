// ContractsFeeOf — the 契約：手数料 rule observed in the dump:
// 賃料 × 手数料率 rounded down to the nearest 100 yen
// (198000 × 0.04 = 7920 → seeded as 7900; 250000 × 0.05 = 12500 stays 12500).
#DECLARE($rent : Integer; $feeRate : Real) -> $fee : Integer

$fee:=(Int(($rent*$feeRate)/100))*100
