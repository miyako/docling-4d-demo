If (FORM Event.code=On Data Change)
	cs.DemoKit.me.applyLanguage(Form.lang)
	// :xliff: labels are resolved when a form is loaded, so the launcher has to
	// be reopened for its own labels to change. The other windows are opened
	// afterwards and pick the new language up at load time.
	Demo_OpenForm("Demo_Launcher")
End if 
