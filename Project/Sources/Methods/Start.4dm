// Start -- startup method and the Demo ▸ Launcher menu item.
//
// The demo opens one launcher window; the four child windows are opened from
// its object methods, in the same process, as nested non-blocking dialogs.
// There is no worker loop: a DIALOG(..., *) window keeps its process alive
// while it is displayed, and every window here belongs to that one process.

#DECLARE($params : Object)

var $title : Text
var $window; $left; $top; $right; $bottom : Integer
var $i : Integer
ARRAY LONGINT($windows; 0)

If (Count parameters=0)
	// Called from On Startup (process 1) or from the menu while process 1 is
	// idle. Both may open the window directly: a CALL WORKER hop from process 1
	// to process 1 would queue the message behind this very method.
	If (Current process#1)
		CALL WORKER(1; Current method name; {})
		return 
	End if 
End if 

// Language first: SET DATABASE LOCALIZATION only affects what is displayed
// after the call, so it has to happen before the bar and the window are built.
//
// Guarded on purpose. The stored choice lives in Storage, and a Storage object
// restored from the data file can refuse a nested write on some builds
// ([-10702], [-10719]); a modal error dialog at startup is far worse than
// starting in the current language, and the switch on the launcher still works.
Try
	cs.DemoKit.me.applyLanguage(cs.DemoKit.me.currentLanguage())
Catch
End try 

// Install the bar on every pass, before any early return: with the last window
// closed the process has no form and therefore no form-associated menu bar.
SET MENU BAR(1)

// The title is localised because the reuse loop above compares against it.
$title:=cs.DemoKit.me.localised("Window_Launcher"; "docling-4d demo")

// Reuse the window when the method runs again (second menu click, second
// startup): match by title inside this process and bring it to the front.
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If ((Window process($window)=Current process) & (Get window title($window)=$title))
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return 
	End if 
End for 

$window:=Open form window("Demo_Launcher"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("Demo_Launcher"; New object; *)
