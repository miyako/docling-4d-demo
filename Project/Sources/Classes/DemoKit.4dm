// DemoKit -- helpers shared by the five demo forms.
//
// A shared singleton: one instance for every process, including the job
// workers that call the conversion callbacks. The class holds no state of its
// own; the little that has to survive (the language choice) lives in Storage.
//
// The forms are about layout and interaction; everything that knows the
// shape of a docling-4d result envelope, the sample catalogue or the
// capability report lives here.

// ---------------------------------------------------------------------------
// samples
// ---------------------------------------------------------------------------

// The documents in Resources/samples, with a one-line reason to look at them.
shared singleton Class constructor()
	
Function samples()->$samples : Collection
	
	$samples:=New collection
	$samples.push(New object("file"; "report_en.pdf"; "title"; "English report · 2 pages, one table"))
	$samples.push(New object("file"; "report_ja.pdf"; "title"; "Japanese report · CJK text layer"))
	$samples.push(New object("file"; "scan_en.png"; "title"; "Scanned purchase order · OCR only"))
	$samples.push(New object("file"; "spec.docx"; "title"; "Word document · headings and lists"))
	$samples.push(New object("file"; "sales.xlsx"; "title"; "Excel workbook · two sheets"))
	$samples.push(New object("file"; "page.html"; "title"; "HTML page · nested markup"))
	$samples.push(New object("file"; "notes.md"; "title"; "Markdown · already structured"))
	
	// ---------------------------------------------------------------------------
	// formats
	// ---------------------------------------------------------------------------
	
	// Curated notes for the formats a reader is most likely to look for. Anything
	// missing falls back to a coarse group note, so all 190 rows say something.
Function get formatNotes()->$notes : Object
	
	$notes:=New object
	$notes.pdf:="PDF · layout model + OCR"
	$notes.docx:="Word · OOXML"
	$notes.doc:="Word 97-2003"
	$notes.docm:="Word · macro enabled"
	$notes.odt:="OpenDocument text"
	$notes.rtf:="Rich Text Format"
	$notes.pages:="Apple Pages"
	$notes.abw:="AbiWord"
	$notes.wpd:="WordPerfect"
	$notes.hwp:="Hangul word processor"
	$notes.xlsx:="Excel · OOXML"
	$notes.xls:="Excel 97-2003"
	$notes.xlsm:="Excel · macro enabled"
	$notes.ods:="OpenDocument sheet"
	$notes.numbers:="Apple Numbers"
	$notes.csv:="Comma separated values"
	$notes.tsv:="Tab separated values"
	$notes.pptx:="PowerPoint · OOXML"
	$notes.ppt:="PowerPoint 97-2003"
	$notes.odp:="OpenDocument presentation"
	$notes.key:="Apple Keynote"
	$notes.png:="Image · OCR"
	$notes.jpg:="Image · OCR"
	$notes.jpeg:="Image · OCR"
	$notes.tif:="Image · OCR, multi-page"
	$notes.tiff:="Image · OCR, multi-page"
	$notes.bmp:="Image · OCR"
	$notes.gif:="Image · OCR"
	$notes.webp:="Image · OCR"
	$notes.heic:="Image · HEIF decoder built in"
	$notes.heif:="Image · HEIF decoder built in"
	$notes.svg:="Vector image · text extracted"
	$notes.wav:="Audio · speech to text"
	$notes.mp3:="Audio · speech to text"
	$notes.m4a:="Audio · speech to text"
	$notes.flac:="Audio · speech to text"
	$notes.ogg:="Audio · speech to text"
	$notes.aac:="Audio · speech to text"
	$notes.mpga:="Audio · speech to text"
	$notes.html:="HTML · main content only"
	$notes.htm:="HTML · main content only"
	$notes.xhtml:="XHTML"
	$notes.mhtml:="Web archive"
	$notes.mht:="Web archive"
	$notes.md:="Markdown · passed through the model"
	$notes.markdown:="Markdown"
	$notes.asciidoc:="AsciiDoc"
	$notes.adoc:="AsciiDoc"
	$notes.tex:="LaTeX source"
	$notes.latex:="LaTeX source"
	$notes.qmd:="Quarto document"
	$notes.rmd:="R Markdown"
	$notes.org:="Org mode"
	$notes.rst:="reStructuredText"
	$notes.ipynb:="Jupyter notebook"
	$notes.epub:="EPUB · chapters"
	$notes.eml:="E-mail · headers and body"
	$notes.msg:="Outlook message"
	$notes.ics:="iCalendar"
	$notes.ical:="iCalendar"
	$notes.icalendar:="iCalendar"
	$notes.vtt:="WebVTT subtitles"
	$notes.json:="JSON · printed as text"
	$notes.jsonl:="JSON lines"
	$notes.ndjson:="JSON lines"
	$notes.xml:="XML"
	$notes.yaml:="YAML"
	$notes.yml:="YAML"
	$notes.toml:="TOML"
	$notes.txt:="Plain text"
	$notes.text:="Plain text"
	$notes.log:="Log file"
	$notes.dclx:="Docling cache · reuse to skip OCR"
	
Function get formatGroups()->$groups : Object
	
	$groups:=New object
	$groups.office:="doc;docm;dot;dotm;dotx;dotx;odt;ott;fodt;rtf;pages;abw;wpd;wp;wp5;wp6;wps;wpt;hwp;hwpx;wps;cwk;mcw;lwp;mw;mw;sda;sdd;sdw;vor;zabw;wq1;wq2;wrk;wri;qpw"
	$groups.sheet:="csv;tsv;slk;sylk;dif;wk1;wk2;wk3;wk4;wks;123;wb1;wb2;wb3;xlr;xlt;xltm;xltx;xlsb;et;ett;sxc;sxg"
	$groups.slide:="fodp;otp;pot;potm;potx;pps;ppsm;ppsx;pptm;sxi;sti;stc;key"
	$groups.image:="cgm;djvu;djv;pbd"
	$groups.code:="bash;bat;c;cc;cfg;cjs;clj;cmake;cmd;conf;cpp;cs;css;cxx;dart;diff;dockerfile;env;erl;ex;exs;fish;go;gql;gradle;graphql;groovy;h;hh;hpp;hs;ini;java;jl;js;jsx;kt;kts;less;lua;m;makefile;mjs;mk;mm;nxml;patch;php;pl;pm;properties;proto;ps1;py;pyi;r;rb;rs;"+"scala;scss;sh;sql;swift;ts;tsx;zsh;tex;latex"
	$groups.data:="dbf;nxml;prn;sgl"
	
Function noteFor($ext : Text)->$note : Text
	
	var $notes; $groups : Object
	$notes:=This.formatNotes
	$groups:=This.formatGroups
	$note:=String($notes[$ext])
	If ($note#"")
		return $note
	End if 
	Case of 
		: (Position(";"+$ext+";"; ";"+$groups.office+";")>0)
			$note:="Word processing document"
		: (Position(";"+$ext+";"; ";"+$groups.sheet+";")>0)
			$note:="Spreadsheet"
		: (Position(";"+$ext+";"; ";"+$groups.slide+";")>0)
			$note:="Presentation"
		: (Position(";"+$ext+";"; ";"+$groups.image+";")>0)
			$note:="Image format"
		: (Position(";"+$ext+";"; ";"+$groups.code+";")>0)
			$note:="Source code · treated as text"
		: (Position(";"+$ext+";"; ";"+$groups.data+";")>0)
			$note:="Data file · treated as text"
		Else 
			$note:="Accepted input format"
	End case 
	
	// The capability report as list box rows: one row per input format.
Function formatRows($capabilities : Object)->$rows : Collection
	
	var $names : Collection
	var $ext : Text
	$rows:=New collection
	$names:=$capabilities.inputFormats
	For each ($ext; $names)
		$rows.push(New object("name"; $ext; "note"; This.noteFor($ext)))
	End for each 
	
	// ---------------------------------------------------------------------------
	// error cases
	// ---------------------------------------------------------------------------
	
	// One entry per documented error code. `hint` says what the demo does; it is
	// shown as soon as the row is selected, before anything is run.
Function errorCases()->$cases : Collection
	
	$cases:=New collection
	$cases.push(New object("id"; "output"; "title"; "Output format not supported"; "code"; "unsupported_output"; \
		"hint"; "to:\"pdf\" — the four outputs are md, json, chunks and dclx. Refused before the engine starts."))
	$cases.push(New object("id"; "option"; "title"; "Unknown option key"; "code"; "invalid_options"; \
		"hint"; "options.bogus — every key is validated against the documented option list."))
	$cases.push(New object("id"; "pages"; "title"; "Malformed page range"; "code"; "invalid_options"; \
		"hint"; "pages:\"9-3\" — a page or a range must be 1-based and ascending."))
	$cases.push(New object("id"; "missing"; "title"; "Input file does not exist"; "code"; "invalid_input"; \
		"hint"; "A 4D.File that was never created. Reported by the component, not the engine."))
	$cases.push(New object("id"; "filename"; "title"; "Text input without a name"; "code"; "invalid_input"; \
		"hint"; "convertText with an empty filename — the engine needs a name to pick a reader."))
	$cases.push(New object("id"; "destination"; "title"; "Destination folder missing"; "code"; "invalid_path"; \
		"hint"; "output:\"file\" into a folder that does not exist. Refused before any work starts."))
	$cases.push(New object("id"; "video"; "title"; "Refused input format"; "code"; "unsupported_input"; \
		"hint"; "A .mp4 file — video is listed in excludedInputFormats and never reaches the engine."))
	$cases.push(New object("id"; "timeout"; "title"; "Timeout"; "code"; "timeout"; \
		"hint"; "timeoutMs:1 — the engine is stopped mid-conversion and the partial work discarded."))
	$cases.push(New object("id"; "cancel"; "title"; "Cancellation"; "code"; "cancelled"; \
		"hint"; "convertAsync then cancel() — the callback still arrives, with error.code = cancelled."))
	
	// ---------------------------------------------------------------------------
	// envelopes
	// ---------------------------------------------------------------------------
	
	// Turn a docling-4d result envelope into something that survives the trip
	// through CALL FORM to another process.
	//
	// The value of an envelope can be Text, Object, Blob or 4D.File. A Blob and a
	// 4D.File reference do not travel between processes ([-10721] "Not supported
	// value type"), so they are reduced to a size and a path here. JSON output is
	// stringified for the same reason: the receiving form re-parses it.
Function pack($result : Variant)->$out : Object
	
	var $type : Integer
	var $value : Variant
	var $isFile : Boolean
	
	$out:=New object("ok"; False)
	If (Value type($result)#Is object)
		$out.code:="not_an_envelope"
		$out.message:="The callback did not receive an object"
		return $out
	End if 
	
	$out.ok:=Bool($result.ok)
	If (Value type($result.meta)=Is object)
		$out.format:=String($result.meta.format)
		$out.source:=String($result.meta.sourceName)
		$out.ms:=Num($result.meta.durationMs)
		$out.upstream:=String($result.meta.upstreamVersion)
	End if 
	
	If (Not($out.ok))
		If (Value type($result.error)=Is object)
			$out.code:=String($result.error.code)
			$out.message:=String($result.error.message)
			If ($result.error.details#Null)
				$out.details:=JSON Stringify($result.error.details; *)
			End if 
		Else 
			$out.code:="unknown_error"
		End if 
	End if 
	
	$value:=$result.value
	$type:=Value type($value)
	Case of 
		: ($type=Is text)
			$out.kind:="text"
			$out.text:=String($value)
		: ($type=Is BLOB)
			$out.kind:="blob"
			$out.bytes:=BLOB size($value)
		: ($type=Is object)
			$isFile:=False
			Try
				$isFile:=OB Instance of($value; 4D.File)
			Catch
				$isFile:=False
			End try
			If ($isFile)
				$out.kind:="file"
				$out.path:=$value.platformPath
				$out.bytes:=$value.size
			Else 
				$out.kind:="object"
				$out.json:=JSON Stringify($value)
			End if 
		: ($type=Is collection)
			$out.kind:="collection"
			$out.json:=JSON Stringify($value)
		Else 
			$out.kind:="type_"+String($type)
	End case 
	
	// The raw envelope, for the Envelope tab. A Blob cannot be serialised, so
	// the fallback says so instead of failing the whole callback.
	Try
		$out.envelope:=JSON Stringify($result; *)
	Catch
		$out.envelope:="The envelope itself could not be serialised (it carries a Blob)."
	End try
	
	// ---------------------------------------------------------------------------
	// rendering
	// ---------------------------------------------------------------------------
	
Function prettyJson($json : Text)->$text : Text
	
	$text:=$json
	If ($json="")
		return ""
	End if 
	Try
		$text:=JSON Stringify(JSON Parse($json); *)
	Catch
		$text:=$json
	End try
	
	// One list box row per chunk, whichever chunker produced them.
Function chunkRows($json : Text)->$rows : Collection
	
	var $root : Object
	var $keys; $list; $headings : Collection
	var $item; $row : Object
	var $key : Text
	var $n : Integer
	
	$rows:=New collection
	If ($json="")
		return $rows
	End if 
	$root:=JSON Parse($json)
	If (Value type($root)#Is object)
		return $rows
	End if 
	$keys:=New collection
	If ($root.hierarchical#Null)
		$keys.push("hierarchical")
	End if 
	If ($root.hybrid#Null)
		$keys.push("hybrid")
	End if 
	For each ($key; $keys)
		$list:=$root[$key]
		For each ($item; $list)
			$n:=$n+1
			$headings:=New collection
			If (Value type($item.headings)=Is collection)
				$headings:=$item.headings
			End if 
			$row:=New object(\
				"n"; String($n); \
				"headings"; This.joinText($headings); \
				"items"; This.joinText($item.doc_items); \
				"text"; String($item.text))
			$rows.push($row)
		End for each 
	End for each 
	
Function joinText($values : Variant)->$text : Text
	
	var $items : Collection
	var $item : Variant
	$text:=""
	If (Value type($values)=Is collection)
		$items:=$values
		For each ($item; $items)
			$text:=($text="") ? String($item) : ($text+", "+String($item))
		End for each 
	End if 
	
	// Two-decimal milliseconds, for a timing line that does not jump around.
Function ms($value : Variant)->$text : Text
	
	$text:=String(Num($value); "###,##0")+" ms"
	
	// Byte counts need a format wide enough for the digits: 4D prints "<<<" when a
	// number does not fit the pattern, so "0.0" is only safe below 10 units. This
	// is the one formatting bug the acceptance run caught on every sample.
Function bytes($value : Variant)->$text : Text
	
	var $n : Integer
	$n:=Num($value)
	Case of 
		: ($n<1024)
			$text:=String($n)+" B"
		: ($n<(1024*1024))
			$text:=String($n/1024; "#,##0.0")+" KB"
		Else 
			$text:=String($n/(1024*1024); "#,##0.0")+" MB"
	End case 
	
	// ---------------------------------------------------------------------------
	// small shared state
	// ---------------------------------------------------------------------------
	
	// The one thing that survives a window: the language choice. Storage accepts
	// only shared objects, so the scalar lives inside one -- and the object is
	// *replaced* inside Use (Storage) rather than mutated through a nested
	// reference. Two runtime errors proved that the difference matters on the
	// second launch, when Storage has been restored from the data file:
	//   [-10702] writing $settings.language after Use ($settings)  -- not writable
	//   [-10719] writing Storage.demo_settings.language inside Use (Storage)
	// Assigning Storage's own property is the one write 4D accepts in every case,
	// and it is also what the 4D skills recommend for Storage. A --dataless
	// headless run never restores Storage, so it never sees either failure.
Function currentLanguage()->$language : Integer
	
	If (Storage.demo_settings=Null)
		Use (Storage)
			Storage.demo_settings:=New shared object("language"; 1)
		End use 
	End if 
	$language:=Num(Storage.demo_settings.language)
	If ($language=0)
		$language:=1
	End if 
	
Function applyLanguage($language : Integer)
	
	If ($language=0)
		$language:=1
	End if 
	Use (Storage)
		Storage.demo_settings:=New shared object("language"; $language)
	End use 
	SET DATABASE LOCALIZATION(($language=2) ? "ja" : "en")
	
	// Localized string with a fallback: an ID missing from the current .lproj
	// returns "", and an empty label looks like a layout bug rather than a
	// translation gap.
Function localised($key : Text; $fallback : Text)->$text : Text
	
	$text:=Localized string($key)
	If ($text="")
		$text:=$fallback
	End if 
	
Function yesNo($value : Variant)->$text : Text
	
	$text:=(Bool($value)=True) ? "yes" : "no"
	