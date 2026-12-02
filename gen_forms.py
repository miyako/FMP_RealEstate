#!/usr/bin/env python3
# Generates the .4DForm sources for the 不動産管理 port (house style).
import json, os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)))
FORMS = os.path.join(ROOT, "Project", "Sources", "Forms")
SOURCES = os.path.join(ROOT, "Project", "Sources")


def write_form(name, window_title, width, height, pages, events=("onLoad",), destination=None, method=True):
    path = os.path.join(FORMS, name)
    os.makedirs(os.path.join(path, "ObjectMethods"), exist_ok=True)
    # Dark mode: the color scheme follows the system; every painted surface
    # carries a class whose light/dark pair lives in styleSheets.css.
    background = {"objects": {}}

    def is_bg(o, w, h):
        return o.get("type") == "rectangle" and o.get("left") == 0 and o.get("top") == 0 \
            and o.get("width") == w and o.get("height") == h

    # Full-bleed background: with rightMargin/bottomMargin 0 the form canvas
    # shrinks to the rightmost/bottommost object, leaving the rest of the
    # window unpainted (black in dark mode). Paint page 0 edge-to-edge so the
    # canvas fills the declared window on every page (multi-tab forms too).
    if not any(is_bg(o, width, height) for page in pages for o in page.values()):
        background["objects"]["bgRect"] = {"type": "rectangle", "left": 0, "top": 0, "width": width, "height": height,
                                           "class": "page-bg", "sizingX": "grow", "sizingY": "grow"}
    form = {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed",
        "windowSizingY": "fixed",
        "windowMinWidth": width,
        "windowMinHeight": height,
        "windowMaxWidth": width,
        "windowMaxHeight": height,
        "rightMargin": 0,
        "bottomMargin": 0,
        "events": list(events),
        "windowTitle": window_title,
        "pages": [background] + [{"objects": p} for p in pages],
    }
    if method:
        form["method"] = "method.4dm"
    if destination:
        form["destination"] = destination
    # Margin rule: every object except a full-bleed background keeps >=20px
    # from the window edge (the bgRect paints the margin strip).
    for page in pages:
        for oname, o in page.items():
            if o.get("type") == "rectangle" and o.get("left", 1) == 0 and o.get("top", 1) == 0 \
                    and o.get("width") == width and o.get("height") == height:
                continue
            l, t = o.get("left"), o.get("top")
            h = o.get("height", BUTTON_HEIGHT if o.get("type") == "button" else 0)
            r, b = l + o.get("width", 0), t + h
            if not (l >= 20 and t >= 20 and r <= width - 20 and b <= height - 20):
                raise SystemExit("%s/%s out of margin: L%s T%s R%s B%s (window %sx%s)"
                                 % (name, oname, l, t, r, b, width, height))
    with open(os.path.join(path, "form.4DForm"), "w", encoding="utf-8") as f:
        json.dump(form, f, ensure_ascii=False, indent=1)
    if method:
        with open(os.path.join(path, "method.4dm"), "w", encoding="utf-8") as f:
            f.write(form_methods.get(name, ""))


# ---------------------------------------------------------------- stylesheets

STYLE_SHEETS_CSS = """/* FMP_RealEstate 不動産管理 — cross-platform sheet.
   Colours live here in light/dark pairs; the forms carry classes only. */

@media (prefers-color-scheme: light) {
  .page-bg { fill: #FFFFFF; stroke: #FFFFFF; }
  rectangle.page-bg { fill: #FFFFFF; stroke: #FFFFFF; }
  .page-bg-tint { fill: #F4F7F4; stroke: #F4F7F4; }
  rectangle.page-bg-tint { fill: #F4F7F4; stroke: #F4F7F4; }
  .muted { stroke: #777777; }
  text.muted { stroke: #777777; }
}

@media (prefers-color-scheme: dark) {
  .page-bg { fill: #1E1E1E; stroke: #1E1E1E; }
  rectangle.page-bg { fill: #1E1E1E; stroke: #1E1E1E; }
  .page-bg-tint { fill: #23282E; stroke: #23282E; }
  rectangle.page-bg-tint { fill: #23282E; stroke: #23282E; }
  .muted { stroke: #A0A0A0; }
  text.muted { stroke: #A0A0A0; }
}
"""

STYLE_SHEETS_MAC_CSS = """/* FMP_RealEstate 不動産管理 — macOS control heights per form theme.
   Heights live here so Liquid Glass renders the rounded variant (>=27px);
   the form JSON carries no button height, which would override this sheet. */

@media (form-theme: liquid-glass) {
  .default { height: 27px; }
  button.default { height: 27px; }
}

@media (form-theme: mac-classic) {
  .default { height: 23px; }
  button.default { height: 23px; }
}
"""


def write_style_sheets():
    with open(os.path.join(SOURCES, "styleSheets.css"), "w", encoding="utf-8") as f:
        f.write(STYLE_SHEETS_CSS)
    with open(os.path.join(SOURCES, "styleSheets_mac.css"), "w", encoding="utf-8") as f:
        f.write(STYLE_SHEETS_MAC_CSS)


form_methods = {}


def obj(name, spec):
    return (name, spec)


def text_obj(text, left, top, width, height, size=13, bold=False, align=None, stroke=None, cls=None):
    s = {"type": "text", "text": text, "left": left, "top": top, "width": width, "height": height, "fontSize": size}
    if cls:
        s["class"] = cls
    if bold:
        s["fontWeight"] = "bold"
    if align:
        s["textAlign"] = align
    if stroke:
        s["stroke"] = stroke
    return s


def label(text, left, top, width=90, height=20, size=13, align=None):
    return text_obj(text, left, top, width, height, size=size, align=align)


def inp(source, left, top, width, height=24, hint="text", enterable=True, multiline=None, wordwrap=None, number_format=None, read_only=False, method_name=None, events=None):
    s = {"type": "input", "dataSource": source, "dataSourceTypeHint": hint, "left": left, "top": top, "width": width, "height": height}
    if not enterable:
        s["enterable"] = False
        s["focusable"] = False
        s["borderStyle"] = "none"
    if multiline:
        s["multiline"] = multiline
    if wordwrap:
        s["wordwrap"] = wordwrap
    if number_format:
        s["numberFormat"] = number_format
    if read_only:
        s["enterable"] = False
        s["focusable"] = False
    if method_name:
        s["method"] = "ObjectMethods/%s.4dm" % method_name
        s["events"] = list(events or [])
    return s


BUTTON_HEIGHT = 27  # Liquid Glass threshold; actual height comes from styleSheets_mac.css


def btn(text, left, top, width, height=28, method_name=None, action=None, size=None, bold=False, default=False):
    # height is set by CSS per form theme (liquid-glass 27px / mac-classic 23px);
    # a height in the form JSON would override the stylesheet, so it is not written.
    s = {"type": "button", "text": text, "left": left, "top": top, "width": width, "class": "default"}
    if size:
        s["fontSize"] = size
    if bold:
        s["fontWeight"] = "bold"
    if default:
        s["defaultButton"] = True
    if action:
        s["action"] = action
    if method_name:
        s["method"] = "ObjectMethods/%s.4dm" % method_name
        s["events"] = ["onClick"]
    return s


def listbox(source, current, left, top, width, height, columns, method_name=None, events=("onSelectionChange",), row_height="30px"):
    # Fitted exception (4dform listbox.md): in a fixed-size window the column
    # widths must sum to list box width - vertical scroll bar (~15px) or a
    # permanent horizontal scroll bar appears. rightToLeft + hidden horizontal
    # scroll bar keeps the columns fitted; the window is fixed, so the
    # rightToLeft resize drift does not arise.
    target = width - 15
    total = sum(c["width"] for c in columns)
    scaled = []
    acc = 0
    for i, c in enumerate(columns):
        if i < len(columns) - 1:
            w = int(round(c["width"] * target / total))
            acc += w
        else:
            w = target - acc
        scaled.append(dict(c, width=max(w, c.get("minWidth", 40))))
    cols = []
    for c in scaled:
        col = {
            "name": c["name"],
            "dataSource": c["dataSource"],
            "width": c["width"],
            "minWidth": c.get("minWidth", 40),
            "truncateMode": "none",
            "enterable": False,
            "header": {"name": "hdr" + c["name"][3:], "text": c["header"]},
        }
        if "align" in c:
            col["horizontalAlign"] = c["align"]
        cols.append(col)
    s = {
        "type": "listbox",
        "listboxType": "collection",
        "dataSource": source,
        "currentItemSource": current,
        "left": left, "top": top, "width": width, "height": height,
        "rowHeight": row_height,
        "verticalAlign": "middle",
        "resizingMode": "rightToLeft",
        "scrollbarHorizontal": "hidden",
        "fill": "automatic",
        "alternateFill": "automaticAlternate",
        "columns": cols,
    }
    if method_name:
        s["method"] = "ObjectMethods/%s.4dm" % method_name
        s["events"] = list(events)
    return s


def drop(source, left, top, width, height=27, method_name=None, events=None):
    s = {"type": "dropdown", "dataSource": source, "dataSourceTypeHint": "object", "left": left, "top": top, "width": width, "height": height}
    if method_name:
        s["method"] = "ObjectMethods/%s.4dm" % method_name
        s["events"] = list(events or [])
    return s


def tab(labels, left, top, width, height=24):
    return {"type": "tab", "labels": labels, "left": left, "top": top, "width": width, "height": height, "action": "gotoPage"}


def om(form, name, code):
    path = os.path.join(FORMS, form, "ObjectMethods", name + ".4dm")
    with open(path, "w", encoding="utf-8") as f:
        f.write(code)


# ---------------------------------------------------------------- Start
form_methods["Start"] = """// 不動産管理 launcher form method.

If (FORM Event.code=On Load)
	// nothing to initialise; the buttons open the five screens
End if
"""

p = {}
p["bgRect"] = {"type": "rectangle", "top": 0, "left": 0, "width": 560, "height": 420, "class": "page-bg-tint", "sizingX": "grow", "sizingY": "grow"}
p["txtTitle"] = text_obj("不動産管理", 20, 40, 520, 36, size=30, bold=True, align="center")
p["txtSub"] = text_obj("4D 移植版 — Claris サンプル App（不動産管理 app0126）", 20, 84, 520, 20, size=13, align="center", cls="muted")
p["btnCustomers"] = btn("顧客一覧", 180, 130, 200, 36, method_name="btnCustomers", size=16)
p["btnProperties"] = btn("物件一覧", 180, 176, 200, 36, method_name="btnProperties", size=16)
p["btnContracts"] = btn("契約一覧", 180, 222, 200, 36, method_name="btnContracts", size=16)
p["btnInvoices"] = btn("請求書一覧", 180, 268, 200, 36, method_name="btnInvoices", size=16)
p["btnSettings"] = btn("設　定", 180, 314, 200, 36, method_name="btnSettings", size=16)
p["btnAbout"] = btn("？ About", 30, 370, 100, 30, method_name="btnAbout")
p["btnClose"] = btn("閉じる", 430, 370, 100, 30, action="cancel")
write_style_sheets()
write_form("Start", "不動産管理", 560, 420, [p], events=("onLoad",), destination="detailScreen")

om("Start", "btnCustomers", """OpenAppWindow("Customers"; "顧客一覧")
""")
om("Start", "btnProperties", """OpenAppWindow("Properties"; "物件一覧")
""")
om("Start", "btnContracts", """OpenAppWindow("Contracts"; "契約一覧")
""")
om("Start", "btnInvoices", """OpenAppWindow("Invoices"; "請求書一覧")
""")
om("Start", "btnSettings", """OpenAppWindow("Settings"; "設定")
""")
om("Start", "btnAbout", """ALERT("不動産管理（4D移植版）\\nClaris FileMaker サンプル App 0126 の移植です。")
""")

# ---------------------------------------------------------------- Customers
form_methods["Customers"] = """// 顧客一覧 form method — list-detail screen.

If (FORM Event.code=On Load)
	SeedIfNeeded
	Form.search:=""
	Form.customerRows:=CustomersListRows("")
	Form.selectedRow:=Null
	CustomersLoadDetail(Null)
	If (Form.customerRows.length>0)
		Form.selectedRow:=Form.customerRows[0]
		CustomersLoadDetail(Form.customerRows[0].ID)
	End if
End if
"""

p = {}
p["txtHeader"] = text_obj("顧客一覧", 20, 20, 220, 22, size=16, bold=True)
p["btnBack"] = btn("戻る", 900, 20, 80, 26, action="cancel")
p["inpSearch"] = inp("Form.search", 20, 46, 280, 24, method_name="inpSearch")
p["inpSearch"]["events"] = ["onAfterKeystroke"]
p["lbCustomers"] = listbox("Form.customerRows", "Form.selectedRow", 20, 78, 280, 520, [
    {"name": "colName", "dataSource": "This.name", "width": 120, "minWidth": 60, "header": "顧客名"},
    {"name": "colZip", "dataSource": "This.zip", "width": 80, "minWidth": 50, "header": "郵便番号"},
    {"name": "colPhone", "dataSource": "This.phone", "width": 80, "minWidth": 50, "header": "電話番号"},
], method_name="lbCustomers")
p["btnNew"] = btn("新規", 20, 608, 90, 28, method_name="btnNew")
p["btnSave"] = btn("保存", 330, 608, 90, 28, method_name="btnSave")
p["btnDelete"] = btn("削除", 430, 608, 90, 28, method_name="btnDelete")
p["lblID"] = label("ID", 330, 60)
p["inpID"] = inp("Form.d.ID", 395, 56, 90, hint="integer", read_only=True)
p["lblName"] = label("顧客名", 330, 96)
p["inpName"] = inp("Form.d.name", 395, 92, 255)
p["lblZip"] = label("郵便番号", 330, 132)
p["inpZip"] = inp("Form.d.zip", 395, 128, 120)
p["lblPhone"] = label("電話番号", 330, 168)
p["inpPhone"] = inp("Form.d.phone", 395, 164, 255)
p["lblFax"] = label("FAX", 330, 204)
p["inpFax"] = inp("Form.d.fax", 395, 200, 255)
p["lblMobile"] = label("携帯電話", 330, 240)
p["inpMobile"] = inp("Form.d.mobile", 395, 236, 255)
p["lblEmail"] = label("メールアドレス", 330, 276)
p["inpEmail"] = inp("Form.d.email", 395, 272, 255)
p["lblAddress"] = label("住所", 330, 312)
p["inpAddress"] = inp("Form.d.address", 395, 308, 255)
p["lblStreet"] = label("番地以降", 330, 348)
p["inpStreet"] = inp("Form.d.streetNumber", 395, 344, 255)
p["lblBuilding"] = label("建物", 330, 384)
p["inpBuilding"] = inp("Form.d.building", 395, 380, 255)
p["lblProps"] = label("物件数", 330, 420)
p["inpProps"] = inp("Form.d.propertyCount", 395, 416, 60, hint="integer", read_only=True)
p["lblNote"] = label("備考", 330, 456)
p["inpNote"] = inp("Form.d.note", 395, 452, 255, height=120, multiline="yes", wordwrap="normal")
write_form("Customers", "顧客一覧", 1000, 660, [p])

om("Customers", "inpSearch", """If (FORM Event.code=On After Keystroke)
	Form.customerRows:=CustomersListRows(Get edited text)
End if
""")
om("Customers", "lbCustomers", """If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		CustomersLoadDetail(Form.selectedRow.ID)
	End if
End if
""")
om("Customers", "btnNew", """CustomersNew(New object("event"; FORM Event))
""")
om("Customers", "btnSave", """CustomersSave(New object("event"; FORM Event))
""")
om("Customers", "btnDelete", """CustomersDelete(New object("event"; FORM Event))
""")

# ---------------------------------------------------------------- Properties
form_methods["Properties"] = """// 物件一覧 form method — list-detail screen with five detail tabs.

If (FORM Event.code=On Load)
	SeedIfNeeded
	Form.search:=""
	Form.propertyRows:=PropertiesListRows("")
	Form.selectedRow:=Null
	Form.owner:=New object("name"; ""; "zip"; ""; "address"; ""; "streetNumber"; ""; "building"; ""; "phone"; ""; "fax"; ""; "mobile"; ""; "email"; "")
	PropertiesLoadDetail(Null)
	If (Form.propertyRows.length>0)
		Form.selectedRow:=Form.propertyRows[0]
		PropertiesLoadDetail(Form.propertyRows[0].ID)
	End if
End if
"""

# page 0 (background): the list column shows on every tab page
bg = {}
bg["txtHeader"] = text_obj("物件一覧", 20, 20, 220, 22, size=16, bold=True)
bg["btnBack"] = btn("戻る", 900, 20, 80, 26, action="cancel")
bg["inpSearch"] = inp("Form.search", 20, 46, 280, 24, method_name="inpSearch")
bg["inpSearch"]["events"] = ["onAfterKeystroke"]
bg["lbProperties"] = listbox("Form.propertyRows", "Form.selectedRow", 20, 78, 280, 520, [
    {"name": "colName", "dataSource": "This.name", "width": 140, "minWidth": 70, "header": "物件名"},
    {"name": "colForm", "dataSource": "This.propertyForm", "width": 140, "minWidth": 70, "header": "形式"},
], method_name="lbProperties")
bg["btnNew"] = btn("新規", 20, 608, 90, 28, method_name="btnNew")
bg["btnSave"] = btn("保存", 120, 608, 90, 28, method_name="btnSave")
bg["btnDelete"] = btn("削除", 220, 608, 90, 28, method_name="btnDelete")

p1 = {}
p1["tabProps"] = tab(["所有者情報", "基本情報", "利用者情報", "契約情報", "物件備考"], 330, 40, 420)
p1["lblOwnerDrop"] = label("顧客（所有者）", 340, 92)
p1["dropOwner"] = drop("Form.customerDrop", 460, 88, 240, method_name="dropOwner", events=["onDataChange"])
p1["lblOwnerZip"] = label("郵便番号", 340, 132)
p1["inpOwnerZip"] = inp("Form.owner.zip", 460, 128, 200, read_only=True)
p1["lblOwnerAddress"] = label("住所", 340, 168)
p1["inpOwnerAddress"] = inp("Form.owner.address", 460, 164, 340, read_only=True)
p1["lblOwnerStreet"] = label("番地以降", 340, 204)
p1["inpOwnerStreet"] = inp("Form.owner.streetNumber", 460, 200, 340, read_only=True)
p1["lblOwnerBuilding"] = label("建物", 340, 240)
p1["inpOwnerBuilding"] = inp("Form.owner.building", 460, 236, 340, read_only=True)
p1["lblOwnerPhone"] = label("電話番号", 340, 276)
p1["inpOwnerPhone"] = inp("Form.owner.phone", 460, 272, 200, read_only=True)
p1["lblOwnerFax"] = label("FAX", 340, 312)
p1["inpOwnerFax"] = inp("Form.owner.fax", 460, 308, 200, read_only=True)
p1["lblOwnerMobile"] = label("携帯電話", 340, 348)
p1["inpOwnerMobile"] = inp("Form.owner.mobile", 460, 344, 200, read_only=True)
p1["lblOwnerEmail"] = label("メールアドレス", 340, 384)
p1["inpOwnerEmail"] = inp("Form.owner.email", 460, 380, 340, read_only=True)

p2 = {}
p2["lblName"] = label("物件名", 340, 92)
p2["inpName"] = inp("Form.d.name", 460, 88, 340)
p2["lblZip"] = label("郵便番号", 340, 132)
p2["inpZip"] = inp("Form.d.zip", 460, 128, 120)
p2["lblAddress"] = label("住所", 340, 168)
p2["inpAddress"] = inp("Form.d.address", 460, 164, 340)
p2["lblStreet"] = label("番地以降", 340, 204)
p2["inpStreet"] = inp("Form.d.streetNumber", 460, 200, 340)
p2["lblBuilding"] = label("建物", 340, 240)
p2["inpBuilding"] = inp("Form.d.building", 460, 236, 340)
p2["lblForm"] = label("形式", 340, 276)
p2["inpForm"] = inp("Form.d.propertyForm", 460, 272, 200)

p3 = {}
p3["lblTenantName"] = label("利用者名", 340, 92)
p3["inpTenantName"] = inp("Form.d.tenantName", 460, 88, 340)
p3["lblTenantZip"] = label("郵便番号", 340, 132)
p3["inpTenantZip"] = inp("Form.d.tenantZip", 460, 128, 120)
p3["lblTenantAddress"] = label("住所", 340, 168)
p3["inpTenantAddress"] = inp("Form.d.tenantAddress", 460, 164, 340)
p3["lblTenantStreet"] = label("番地以降", 340, 204)
p3["inpTenantStreet"] = inp("Form.d.tenantStreetNumber", 460, 200, 340)
p3["lblTenantBuilding"] = label("建物", 340, 240)
p3["inpTenantBuilding"] = inp("Form.d.tenantBuilding", 460, 236, 340)
p3["lblTenantPhone"] = label("電話番号", 340, 276)
p3["inpTenantPhone"] = inp("Form.d.tenantPhone", 460, 272, 200)
p3["lblTenantFax"] = label("FAX", 340, 312)
p3["inpTenantFax"] = inp("Form.d.tenantFax", 460, 308, 200)
p3["lblTenantMobile"] = label("携帯電話", 340, 348)
p3["inpTenantMobile"] = inp("Form.d.tenantMobile", 460, 344, 200)

p4 = {}
p4["lbContracts"] = listbox("Form.contractRows", "Form.selectedContract", 340, 80, 400, 420, [
    {"name": "colName", "dataSource": "This.name", "width": 120, "minWidth": 60, "header": "契約名"},
    {"name": "colStart", "dataSource": "This.startDate", "width": 90, "minWidth": 60, "header": "開始日"},
    {"name": "colEnd", "dataSource": "This.endDate", "width": 90, "minWidth": 60, "header": "終了日"},
    {"name": "colRent", "dataSource": "This.rent", "width": 100, "minWidth": 60, "header": "賃料"},
], method_name="lbContracts")
p4["btnAddContract"] = btn("契約を追加", 340, 510, 120, 28, method_name="btnAddContract")

p5 = {}
p5["lblNote"] = label("物件備考", 340, 60)
p5["inpNote"] = inp("Form.d.note", 340, 84, 400, height=300, multiline="yes", wordwrap="normal")

write_form("Properties", "物件一覧", 1000, 660, [bg, p1, p2, p3, p4, p5])

om("Properties", "inpSearch", """If (FORM Event.code=On After Keystroke)
	Form.propertyRows:=PropertiesListRows(Get edited text)
End if
""")
om("Properties", "lbProperties", """If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		PropertiesLoadDetail(Form.selectedRow.ID)
	End if
End if
""")
om("Properties", "lbContracts", """If (FORM Event.code=On Selection Change)
	// the 契約情報 tab list is informational; editing happens on the 契約 screen
End if
""")
om("Properties", "dropOwner", """If (FORM Event.code=On Data Change)
	PropertiesLoadOwnerDisplay
End if
""")
om("Properties", "btnNew", """PropertiesNew(New object("event"; FORM Event))
""")
om("Properties", "btnSave", """PropertiesSave(New object("event"; FORM Event))
""")
om("Properties", "btnDelete", """PropertiesDelete(New object("event"; FORM Event))
""")
om("Properties", "btnAddContract", """OpenAppWindow("Contracts"; "契約一覧")
""")

# ---------------------------------------------------------------- Contracts
form_methods["Contracts"] = """// 契約一覧 form method — list-detail screen.

If (FORM Event.code=On Load)
	SeedIfNeeded
	Form.search:=""
	Form.contractRows:=ContractsListRows("")
	Form.selectedRow:=Null
	ContractsLoadDetail(Null)
	If (Form.contractRows.length>0)
		Form.selectedRow:=Form.contractRows[0]
		ContractsLoadDetail(Form.contractRows[0].ID)
	End if
End if
"""

p = {}
p["txtHeader"] = text_obj("契約一覧", 20, 20, 220, 22, size=16, bold=True)
p["btnBack"] = btn("戻る", 900, 20, 80, 26, action="cancel")
p["inpSearch"] = inp("Form.search", 20, 46, 280, 24, method_name="inpSearch")
p["inpSearch"]["events"] = ["onAfterKeystroke"]
p["lbContracts"] = listbox("Form.contractRows", "Form.selectedRow", 20, 78, 280, 520, [
    {"name": "colName", "dataSource": "This.name", "width": 120, "minWidth": 70, "header": "契約名"},
    {"name": "colStart", "dataSource": "This.startDate", "width": 80, "minWidth": 50, "header": "開始日"},
    {"name": "colEnd", "dataSource": "This.endDate", "width": 80, "minWidth": 50, "header": "終了日"},
], method_name="lbContracts")
p["btnNew"] = btn("新規", 20, 608, 90, 28, method_name="btnNew")
p["btnSave"] = btn("保存", 120, 608, 90, 28, method_name="btnSave")
p["btnDelete"] = btn("削除", 220, 608, 90, 28, method_name="btnDelete")
p["lblProperty"] = label("物件", 330, 60)
p["dropProperty"] = drop("Form.propertyDrop", 440, 56, 210)
p["lblName"] = label("契約名", 330, 96)
p["inpName"] = inp("Form.d.name", 440, 92, 210)
p["lblStart"] = label("開始日", 330, 132)
p["inpStart"] = inp("Form.d.startDate", 440, 128, 120, hint="date")
p["lblEnd"] = label("終了日", 330, 168)
p["inpEnd"] = inp("Form.d.endDate", 440, 164, 120, hint="date")
p["lblRent"] = label("賃料", 330, 204)
p["inpRent"] = inp("Form.d.rent", 440, 200, 120, hint="number", number_format="###,##0")
p["lblFeeRate"] = label("手数料率（%）", 330, 240)
p["inpFeeRate"] = inp("Form.d.feeRatePct", 440, 236, 60, hint="number")
p["lblFee"] = label("手数料", 330, 276)
p["inpFee"] = inp("Form.d.fee", 440, 272, 120, hint="number", number_format="###,##0", read_only=True)
p["lblRemaining"] = label("残り日数", 330, 312)
p["inpRemaining"] = inp("Form.d.remainingDays", 440, 308, 80, hint="integer", read_only=True)
p["lblLastInv"] = label("最終請求日", 330, 348)
p["inpLastInv"] = inp("Form.d.lastInvoicedDate", 440, 344, 120, hint="date", read_only=True)
p["lblNote"] = label("備考", 330, 384)
p["inpNote"] = inp("Form.d.note", 440, 380, 210, height=100, multiline="yes", wordwrap="normal")
p["btnCreateInvoice"] = btn("請求書を作成", 330, 608, 140, 28, method_name="btnCreateInvoice")
write_form("Contracts", "契約一覧", 1000, 660, [p])

om("Contracts", "inpSearch", """If (FORM Event.code=On After Keystroke)
	Form.contractRows:=ContractsListRows(Get edited text)
End if
""")
om("Contracts", "lbContracts", """If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		ContractsLoadDetail(Form.selectedRow.ID)
	End if
End if
""")
om("Contracts", "btnNew", """ContractsNew(New object("event"; FORM Event))
""")
om("Contracts", "btnSave", """ContractsSave(New object("event"; FORM Event))
""")
om("Contracts", "btnDelete", """ContractsDelete(New object("event"; FORM Event))
""")
om("Contracts", "btnCreateInvoice", """ContractsCreateInvoice(New object("event"; FORM Event))
""")

# ---------------------------------------------------------------- Invoices
form_methods["Invoices"] = """// 請求書一覧 form method — list-detail screen with line items.

If (FORM Event.code=On Load)
	SeedIfNeeded
	Form.search:=""
	Form.invoiceRows:=InvoicesListRows("")
	Form.selectedRow:=Null
	Form.lineRows:=New collection()
	Form.selectedLine:=Null
	Form.totalExTax:=""
	Form.totalTax:=""
	Form.totalIncTax:=""
	InvoicesLoadDetail(Null)
	If (Form.invoiceRows.length>0)
		Form.selectedRow:=Form.invoiceRows[0]
		InvoicesLoadDetail(Form.invoiceRows[0].ID)
	End if
	If (Form.selectedID#Null)
		// opened by 請求書を作成 with a target invoice
		InvoicesSelect(Form.selectedID)
	End if
End if
"""

p = {}
p["txtHeader"] = text_obj("請求書一覧", 20, 20, 220, 22, size=16, bold=True)
p["btnBack"] = btn("戻る", 900, 20, 80, 26, action="cancel")
p["inpSearch"] = inp("Form.search", 20, 46, 280, 24, method_name="inpSearch")
p["inpSearch"]["events"] = ["onAfterKeystroke"]
p["lbInvoices"] = listbox("Form.invoiceRows", "Form.selectedRow", 20, 78, 280, 520, [
    {"name": "colTitle", "dataSource": "This.title", "width": 120, "minWidth": 70, "header": "タイトル"},
    {"name": "colCreated", "dataSource": "This.createdDate", "width": 80, "minWidth": 50, "header": "作成日"},
    {"name": "colSent", "dataSource": "This.sentDate", "width": 80, "minWidth": 50, "header": "送付日"},
], method_name="lbInvoices")
p["btnNew"] = btn("新規", 20, 608, 70, 28, method_name="btnNew")
p["btnSave"] = btn("保存", 100, 608, 70, 28, method_name="btnSave")
p["btnDelete"] = btn("削除", 180, 608, 70, 28, method_name="btnDelete")
p["btnPDF"] = btn("PDF出力", 260, 608, 90, 28, method_name="btnPDF")
p["lblCustomer"] = label("顧客", 440, 60)
p["dropCustomer"] = drop("Form.customerDrop", 550, 56, 220)
p["lblProperty"] = label("物件", 440, 96)
p["dropProperty"] = drop("Form.propertyDrop", 550, 92, 220)
p["lblContract"] = label("契約", 440, 132)
p["dropContract"] = drop("Form.contractDrop", 550, 128, 220)
p["lblTitle"] = label("タイトル", 440, 168)
p["inpTitle"] = inp("Form.d.title", 550, 164, 220)
p["lblCreated"] = label("作成日", 440, 204)
p["inpCreated"] = inp("Form.d.createdDate", 550, 200, 120, hint="date")
p["lblSent"] = label("送付日", 440, 240)
p["inpSent"] = inp("Form.d.sentDate", 550, 236, 120, hint="date")
p["lblTaxRate"] = label("消費税率（%）", 440, 276)
p["inpTaxRate"] = inp("Form.d.taxRatePct", 550, 272, 60, hint="number")
p["lbLines"] = listbox("Form.lineRows", "Form.selectedLine", 440, 308, 340, 160, [
    {"name": "colItem", "dataSource": "This.itemName", "width": 120, "minWidth": 60, "header": "項目名"},
    {"name": "colQty", "dataSource": "This.qty", "width": 50, "minWidth": 40, "header": "数量"},
    {"name": "colUnitEx", "dataSource": "This.unitPriceEx", "width": 90, "minWidth": 60, "header": "税抜単価"},
    {"name": "colAmount", "dataSource": "This.amountEx", "width": 80, "minWidth": 60, "header": "税抜金額"},
])
p["btnAddLine"] = btn("行追加", 440, 476, 80, 26, method_name="btnAddLine")
p["btnDelLine"] = btn("行削除", 530, 476, 80, 26, method_name="btnDelLine")
p["lblTotalEx"] = label("税抜合計", 800, 312)
p["inpTotalEx"] = inp("Form.totalExTax", 800, 332, 170, read_only=True)
p["lblTax"] = label("消費税額", 800, 362)
p["inpTax"] = inp("Form.totalTax", 800, 382, 170, read_only=True)
p["lblTotalInc"] = label("税込合計", 800, 412)
p["inpTotalInc"] = inp("Form.totalIncTax", 800, 432, 170, read_only=True)
p["lblMessage"] = label("通信欄", 440, 506)
p["inpMessage"] = inp("Form.d.message", 440, 526, 530, height=48, multiline="yes", wordwrap="normal")
p["lblNote"] = label("備考", 440, 580)
p["inpNote"] = inp("Form.d.note", 440, 598, 530, height=40, multiline="yes", wordwrap="normal")
write_form("Invoices", "請求書一覧", 1000, 660, [p])

om("Invoices", "inpSearch", """If (FORM Event.code=On After Keystroke)
	Form.invoiceRows:=InvoicesListRows(Get edited text)
End if
""")
om("Invoices", "lbInvoices", """If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		InvoicesLoadDetail(Form.selectedRow.ID)
	End if
End if
""")
om("Invoices", "btnNew", """InvoicesNew(New object("event"; FORM Event))
""")
om("Invoices", "btnSave", """InvoicesSave(New object("event"; FORM Event))
""")
om("Invoices", "btnDelete", """InvoicesDelete(New object("event"; FORM Event))
""")
om("Invoices", "btnAddLine", """InvoiceLinesAdd(New object("event"; FORM Event))
""")
om("Invoices", "btnDelLine", """InvoiceLinesDelete(New object("event"; FORM Event))
""")
om("Invoices", "btnPDF", """var $path : Text
If (Form.d=Null) || (Form.d.isNew) || (Form.d.ID=Null)
	ALERT("請求書を保存してから PDF 出力してください。")
Else
	$path:=Folder(fk desktop folder).platformPath+"請求書_"+String(Form.d.ID)+".pdf"
	If (InvoiceExportPDF(Form.d.ID; $path))
		OPEN URL($path)  // opens in the OS default viewer (Preview on macOS)
	Else
		ALERT("PDF の出力に失敗しました。")
	End if
End if
""")

# ---------------------------------------------------------------- Settings
form_methods["Settings"] = """// 設定 form method.

If (FORM Event.code=On Load)
	SeedIfNeeded
	SettingsLoad
End if
"""

p = {}
p["txtHeader"] = text_obj("設定", 20, 20, 220, 22, size=16, bold=True)
p["btnBack"] = btn("戻る", 540, 20, 80, 26, action="cancel")
p["lblCompanyName"] = label("会社名", 20, 60)
p["inpCompanyName"] = inp("Form.d.companyName", 120, 56, 300)
p["lblZip"] = label("郵便番号", 20, 96)
p["inpZip"] = inp("Form.d.zip", 120, 92, 120)
p["lblAddress"] = label("住所", 20, 132)
p["inpAddress"] = inp("Form.d.address", 120, 128, 300)
p["lblStreet"] = label("番地以降", 20, 168)
p["inpStreet"] = inp("Form.d.streetNumber", 120, 164, 300)
p["lblBuilding"] = label("建物", 20, 204)
p["inpBuilding"] = inp("Form.d.building", 120, 200, 300)
p["lblPhone"] = label("電話番号", 20, 240)
p["inpPhone"] = inp("Form.d.phone", 120, 236, 200)
p["lblFax"] = label("FAX", 20, 276)
p["inpFax"] = inp("Form.d.fax", 120, 272, 200)
p["lblWebsite"] = label("ウェブサイト", 20, 312)
p["inpWebsite"] = inp("Form.d.website", 120, 308, 300)
p["lblEmail"] = label("メールアドレス", 20, 348)
p["inpEmail"] = inp("Form.d.email", 120, 344, 300)
p["lblRegNo"] = label("請求書登録番号", 20, 384)
p["inpRegNo"] = inp("Form.d.invoiceRegNo", 120, 380, 200)
p["lblTaxRate"] = label("基本税率（%）", 20, 420)
p["inpTaxRate"] = inp("Form.d.baseTaxRatePct", 120, 416, 60, hint="number")
p["lblBank"] = label("振込先", 20, 456)
p["inpBank"] = inp("Form.d.bankAccount", 120, 452, 300, height=80, multiline="yes", wordwrap="normal")
p["btnSave"] = btn("保存", 20, 548, 90, 28, method_name="btnSave")
write_form("Settings", "設定", 640, 600, [p])

om("Settings", "btnSave", """SettingsSave(New object("event"; FORM Event))
""")

# ---------------------------------------------------------------- InvoicePrint
pp = {}
pp["sellerText"] = inp("Form.sellerText", 40, 40, 515, 80, multiline="yes", wordwrap="normal", read_only=True)
pp["dateText"] = inp("Form.dateText", 40, 130, 200, 20, read_only=True)
pp["customerText"] = inp("Form.customerText", 40, 160, 300, 24, read_only=True)
pp["titleText"] = inp("Form.titleText", 40, 200, 515, 30, read_only=True)
pp["titleText"]["fontSize"] = 18
pp["titleText"]["fontWeight"] = "bold"
pp["bodyText"] = inp("Form.bodyText", 40, 240, 515, 460, multiline="yes", wordwrap="none", read_only=True)
pp["bodyText"]["fontFamily"] = "Menlo"
pp["footerText"] = inp("Form.footerText", 40, 770, 515, 20, read_only=True)
pp["footerText"]["fontSize"] = 9
pp["footerText"]["stroke"] = "#888888"
write_form("InvoicePrint", "請求書", 595, 842, [pp], events=(), destination="detailPrinter", method=False)

print("forms written")
