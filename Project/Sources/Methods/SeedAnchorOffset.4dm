// SeedAnchorOffset — days to add to every dumped date so the demo is live today.
// The dump's newest seeded date (2023-10-09, the draft invoice's 作成日) is the
// anchor: shifting by Current date - anchor keeps the relative order of all
// seeded dates and makes the draft invoice open on "today" on first launch.
// See the 4dfmp12 skill, "Verification workflow" step 5.
#DECLARE -> $offset : Integer

var $seed : Object
$seed:=JSON Parse(File("/RESOURCES/seed.json").getText())

$offset:=Current date-Date($seed.anchor)
