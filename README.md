# 不動産管理 — a 4D port of the Claris FileMaker sample app0126

This project is a port of the Claris FileMaker sample application
[不動産管理 (Real Estate Management, app0126)](https://content.claris.com/jpapps/0126)
to a 4D 21.2 project. The FileMaker source file (`fm/不動産管理.fmp12`) was
dumped with [`fmp2json`](https://github.com/miyako/skills) and the schema,
sample data and behaviour were re-created as native 4D ORDA + list-detail
forms.

![Start](docs/previews/light/start.png)
![Invoices](docs/previews/light/invoices.png)

## Running

Open `Project/FMP_RealEstate.4DProject` with 4D 21.2 (build 21.100695 or
later). On first launch the startup method seeds `Resources/seed.json` — the
sample data of the original file — into a fresh data file, with all dates
shifted so the demo is live on any day (see *Date shift* below).

## Mapping

| FileMaker | 4D port |
|---|---|
| 顧客 | `Customers` table + `Customers` list-detail form |
| 物件 | `Properties` table + `Properties` form (5 tabs: 所有者/基本/利用者/契約/備考) |
| 契約 | `Contracts` table + `Contracts` form |
| 請求書 | `Invoices` table + `Invoices` form (line items + totals + PDF export) |
| 請求書_項目 | `InvoiceLines` table (rows of the 請求書 detail) |
| 設定 | `Settings` table + `Settings` form |
| unstored calc 契約：残り日数 | computed attribute `ContractsEntity.remainingDays` |
| unstored calc 顧客：物件：契約数 | computed attribute `CustomersEntity.propertyCount` |
| unstored calc 請求書 税抜合計/消費税額/税込合計 | recomputed per save in `InvoiceTotals` (fmp2json drops unstored calculations per record) |
| 契約：手数料 (賃料×率, rounded down to ¥100) | `ContractsFeeOf` (`Int(rent×rate/100)×100`) |
| script buttons | per-button ObjectMethods (`Project/Sources/Forms/<Form>/ObjectMethods/*.4dm`) |
| PDF export via FileMaker PDF | classic printing engine in `InvoiceExportPDF` (`SET PRINT OPTION` + `OPEN PRINTING JOB` + `FORM LOAD` + `PRINT FORM`), written to the desktop as `請求書_<ID>.pdf` |

## Porting decisions

* **Orphan foreign key repaired.** The dump's third invoice (Id 29) references
  a contract UUID that does not exist in 契約 — an orphan left in the original
  sample. The port points it at the contract of the same property
  (富士山駐車場), which is what the original screen showed. The invoice is
  otherwise a draft (no title, no 送付日, created on the anchor date).
* **Fee rounding.** 198000×0.04=7920 is seeded as 7900 — the original stores
  the rounded value, so the port keeps the stored value and recomputes the
  same way (`Int(.../100)*100`, values are always positive).
* **Date shift.** Every seeded date is offset by `Current date − 2023-10-09`
  (the draft invoice's 作成日), so 残り日数 and the "today" draft invoice stay
  live. Seed dates are relative to that anchor, not to now, so the sample
  stays faithful to the original.
* **Line item 管理料 18000** is the illustrative value found in the dump; the
  請求書作成 button (`ContractsCreateInvoice`) prefills a new 管理料 line from
  the contract's 手数料 instead.
* **Dropped FileMaker boilerplate** fields (creation/modification
  user+timestamp, serial numbers, FM-specific UI globals) have no 4D
  equivalent worth porting; 4D keeps its own record metadata and journal.
* **Invoice lines are display-only** in the form (add/delete rows that
  recalculate), matching the original's line editor without the sub-summary
  printing features.
* **Percent fields.** feeRate/taxRate/baseTaxRate are stored as fractions
  (0.04/0.1); the forms edit ×100 values (`Form.d.feeRatePct` etc.) and the
  Save methods divide back — Japanese users type 4, not 0.04.

## Chokepoints, failures and findings

* **`fmp2json` rows are keyed objects**, not positional arrays — `{col:
  value}` per record, so column/record misalignment is impossible if you
  iterate the object. Unstored calculations are dropped *per record* (the
  column still appears in the schema), so totals must be recomputed.
* **Shift-JIS zip extraction.** `unzip` fails with "Illegal byte sequence" on
  the Japanese filenames inside the FileMaker zip; use Python's `zipfile`
  with `name.encode('cp437').decode('shift-jis')`.
* **4D Write Pro crashes tool4d headless builds** (SIGSEGV in
  `WriteImportInternal` when calling `WP New`) — the PDF export therefore uses
  the classic printing engine, which also gives pixel-exact control over the
  invoice layout.
* **Empty text round-trips as NULL.** Assigning `""` to a text attribute and
  saving stores NULL; the value comes back Null after a reload. This mirrors
  the FileMaker dump, where empty fields are simply absent keys — and it is
  why every display path goes through `NzText`. (Beware the ORDA entity cache:
  reading the same entity again does not prove what is on disk.)
* **NULL arguments raise error 54.** Passing NULL to a typed parameter
  (`#DECLARE($day : Date)`, `$id : Integer`) fails with "Argument types are
  incompatible". Load/format methods take `Variant` and test `=Null`.
  In the GUI this error shows as a *modal dialog* — a headless capture
  "hangs" with no output, so run the logic headless first.
* **No `Floor()` and no `Integer()` in 4D** — use `Int()` (truncation is fine
  for positive yen amounts). 4D also has no arithmetic precedence
  (`a+b*c` is left-to-right) and no line-continuation character, so
  `New object(...)` calls stay on one line.
* **Date columns need compact formats.** `2026年12月1日` truncates in a 65 px
  list column even with `truncateMode:"none"`; list rows use `FormatDateShort`
  (`2026/12/1`) and the detail keeps the long form.
* **JSON `\n` parses to LF**, not the CR that 4D text conventions assume —
  assert on `Position()` of substrings, never on exact line-break
  composition (the 振込先 `イオン銀行　本店\n2023456` needed exactly that).
* **Dark mode needs painted surfaces in CSS, not a `colorScheme` pin.**
  The first fix pinned `"colorScheme": "light"` — correct but a dead end:
  the app ignored the user's dark desktop. The real rule: leave
  `colorScheme` unset so native widgets and default text follow the
  system, and give every painted surface (the full-bleed background, muted
  captions) a class whose light/dark pair lives in `styleSheets.css`
  (`prefers-color-scheme` media queries). A JSON `fill` beats any CSS
  rule, so the hex values had to leave the form JSON entirely.
* **List box columns must leave room for the vertical scroll bar.** With
  `resizingMode: "legacy"` and column widths summing exactly to the list
  box width, the ~15px vertical scroll bar pushes the last column out and
  a permanent horizontal scroll bar appears (user report on 顧客一覧).
  Fixed-size windows use the documented fitted exception:
  `resizingMode: "rightToLeft"`, `scrollbarHorizontal: "hidden"`, column
  widths summing to list box width − 15.
* **Buttons need `height` removed, not raised.** Under Liquid Glass a push
  button renders the rounded translucent variant only at ≥27px, and a
  `height` in the form JSON would override any stylesheet. All buttons
  carry `class: "default"` with no height; `styleSheets_mac.css` sets
  27px under `form-theme: liquid-glass` and 23px under `mac-classic`.
  Dropdowns keep their height in the JSON (27px).
* **A form canvas shrinks to its rightmost/bottommost object** when
  `rightMargin`/`bottomMargin` are 0 and no full-bleed background rectangle
  exists: the list forms declared 1000×660 windows but their canvas was
  980×636, so the window showed unpainted (black) strips and the edge
  buttons appeared to touch the window frame. Every form now carries a
  full-bleed background on page 0 (visible on all tab pages), and the
  generator asserts a ≥20px inset for every other object.

## Layout

* `Project/` — the 4D project (catalog, forms, methods, classes).
* `Resources/seed.json` — the sample data, verbatim from the dump.
* `fmp.json` — the `fmp2json` dump of the original file (reference).
* `docs/previews/light/` and `docs/previews/dark/` — runtime captures of every screen in both appearances (4D 21.2, macOS 26, Liquid Glass).
* `gen_forms.py` — the generator that wrote the seven forms and their object
  methods; kept as a development tool (`python3 gen_forms.py` regenerates
  `Project/Sources/Forms/`), not part of the shipped project.
* `fm/不動産管理.fmp12` — the original FileMaker source (not committed).
