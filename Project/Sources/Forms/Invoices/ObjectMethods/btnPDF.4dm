var $path : Text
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
