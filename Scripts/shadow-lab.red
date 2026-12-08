Red [
	Title:   "Shadow Lab"
	File:    %shadow-lab.red
	Version: 1.0.0
	Needs:   View
	Notes:   {
		Edits Draw shadows live, in the spirit of %gradient-lab.red. Pick a preset and a shape, set up to
		three shadows, click a color swatch to edit it with the R, G, B, A sliders (A: 0 = opaque).
		Typing or pasting Draw code in the code area sets the controls from it (red text: not understood).
	}
]

shadow-lab: context [
	text-font: make font! [size: 60 style: 'bold]
	code-font: make font! [name: system/view/fonts/fixed size: 9]
	star: draw make image! [240x240 0.0.0.255] [				;-- transparent: the shadow follows the star
		pen off
		fill-pen 235.110.40
		polygon 120x8 151x88 236x90 170x142 192x232 120x182 48x232 70x142 4x90 89x88
	]
	accent: 80.140.235

	;-- name, commands, smallest line width (text takes the pen color); Custom takes the shape of pasted code
	shapes: [
		"Rounded box"	[box 130x130 370x370 28]							0
		"Box"			[box 130x130 370x370]								0
		"Circle"		[circle 250x250 125]								0
		"Ellipse"		[ellipse 80x165 340x170]							0
		"Triangle"		[triangle 250x100 400x390 100x390]					0
		"Line"			[line 110x390 390x110]								12
		"Text"			[font text-font text 75x205 "Shadow"]				1
		"Image"			[image star 130x130]								0
		"Custom"		[polygon 250x90 410x200 350x400 150x400 90x200]		0
	]

	;-- bg <color>, fill <color>, pen <color> <width>, shadow <offset> <blur> <spread> <color> [inset]
	presets: [
		"Soft"			[bg 235.238.243 fill white pen accent 0 shadow 0x12 28 0 0.0.0.170]
		"Elevation"		[bg 235.238.243 fill white pen accent 0 shadow 0x2 4 0 0.0.0.170 shadow 0x18 36 -4 0.0.0.180]
		"Hard"			[bg white fill 255.200.60 pen black 4 shadow 14x14 0 0 black]
		"Glow"			[bg 25.28.40 fill 0.200.255 pen accent 0 shadow 0x0 40 0 0.200.255 shadow 0x0 12 0 255.255.255.100]
		"Neumorphism"	[bg 225.228.235 fill 225.228.235 pen accent 0 shadow -14x-14 28 0 white shadow 14x14 28 0 0.0.0.170]
		"Pressed"		[bg 225.228.235 fill 225.228.235 pen accent 0 shadow 12x12 18 0 0.0.0.150 inset shadow -12x-12 18 0 white inset]
		"Outline"		[bg white fill white pen accent 0 shadow 0x0 0 12 accent shadow 0x0 0 6 235.110.40]
	]

	swatch-frame:	[pen gray box 0x0 43x21]
	swatch-picked:	[pen black line-width 2 box 1x1 43x21 pen white line-width 1 box 3x3 41x19]
	copy-icon: [												;-- two pages, the back one drawn where it shows
		pen 120.120.130 line-width 1.5 fill-pen off
		shape [move 6x12 line 5x12 arc 3x10 2 2 0 sweep line 3x5 arc 5x3 2 2 0 sweep line 10x3 arc 12x5 2 2 0 sweep line 12x6]
		box 7x7 16x16 2
	]
	check-icon: [pen 40.160.70 line-width 2 fill-pen off line 4x10 8x14 16x5]

	default-shadow: object [
		on?:	no
		inset?:	no
		offset:	10x10
		blur:	16
		spread:	0
		color:	0.0.0.150
	]

	lab: object [												;-- what the controls show
		shape:		1
		fill:		none
		pen:		none
		line-width:	0
		bg:			none
		shadows:	collect [loop 3 [keep make default-shadow []]]
		current:	1											;-- the shadow the controls edit
		swatch:		none										;-- the swatch the R, G, B, A sliders edit
		pasted:		none										;-- shape of pasted code, drawn instead of the list's
	]

	;-- faces, set by the layout
	canvas: code-area: none
	preset-list: shape-list: sh-list: none
	sw-fill: sw-bg: sw-pen: sw-shadow: none
	ck-on: ck-inset: none
	sld-lw: sld-ox: sld-oy: sld-blur: sld-spread: none
	num-lw: num-ox: num-oy: num-blur: num-spread: none
	sld-r: sld-g: sld-b: sld-a: none
	num-r: num-g: num-b: num-a: none

	get-slider: function [
		"Value of slider sld in its range (its extra), also shown in num"
		sld		[object!]
		num		[object!]
		return:	[integer!]
	][
		range: sld/extra
		v: to integer! round range/x + ((to float! sld/data) * (range/y - range/x))
		num/text: form v
		v
	]

	set-slider: function [
		"Moves slider sld to value v of its range (its extra), clamped, and shows v in num"
		sld		[object!]
		num		[object!]
		v		[integer!]
	][
		range: sld/extra
		sld/data: to percent! max 0.0 min 1.0 (v - range/x) / to float! range/y - range/x
		num/text: form v
	]

	update-lab: function [
		"Redraws the canvas and, unless /keep, writes the code from lab"
		/keep "Leaves the code as typed"
	][
		lines: make block! 8
		append/only lines either zero? lab/line-width [
			[pen off]
		][
			compose [pen (lab/pen) line-width (lab/line-width)]
		]
		append/only lines either all [
			4 = length? lab/fill
			255 = lab/fill/4									;-- fully transparent: no fill
		][
			[fill-pen off]
		][
			compose [fill-pen (lab/fill)]
		]
		foreach s lab/shadows [
			if s/on? [
				line: compose [shadow (s/offset) (s/blur) (s/spread) (s/color)]
				if s/inset? [append line 'inset]
				append/only lines line
			]
		]
		append/only lines any [lab/pasted shapes/(lab/shape * 3 - 1)]
		blk: make block! 32
		code: make string! 256
		foreach line lines [
			append blk line
			repend code [mold/only line newline]
		]
		canvas/color: lab/bg
		canvas/draw: blk
		unless keep [
			code-area/font/color: none
			code-area/text: code
		]
	]

	pick-swatch: function [
		"Frames swatch face, whose color the R, G, B, A sliders then edit"
		face	[object!]
	][
		if lab/swatch [lab/swatch/draw: swatch-frame]
		lab/swatch: face
		face/draw: swatch-picked
		c: face/color + 0.0.0.0									;-- with an alpha, 0 when it has none
		set-slider sld-r num-r c/1
		set-slider sld-g num-g c/2
		set-slider sld-b num-b c/3
		set-slider sld-a num-a c/4
	]

	set-channel: function [
		"Sets channel i of the framed swatch's color from slider sld"
		i		[integer!]
		sld		[object!]
		num		[object!]
	][
		c: lab/swatch/color + 0.0.0.0
		c/:i: get-slider sld num
		if zero? c/4 [c: as-color c/1 c/2 c/3]
		lab/swatch/color: c
		case [
			same? lab/swatch sw-fill	[lab/fill: c]
			same? lab/swatch sw-pen		[lab/pen: c]
			same? lab/swatch sw-bg		[lab/bg: c]
			same? lab/swatch sw-shadow	[lab/shadows/(lab/current)/color: c]
		]
		update-lab
	]

	set-param: function [
		"Sets field of the edited shadow from slider sld"
		field	[word!]
		sld		[object!]
		num		[object!]
	][
		s: lab/shadows/(lab/current)
		v: get-slider sld num
		switch field [
			ox		[s/offset/x: v]
			oy		[s/offset/y: v]
			blur	[s/blur: v]
			spread	[s/spread: v]
		]
		update-lab
	]

	sync-shadow: function [
		"Shows the edited shadow in the controls"
	][
		s: lab/shadows/(lab/current)
		ck-on/data: s/on?
		ck-inset/data: s/inset?
		set-slider sld-ox num-ox s/offset/x
		set-slider sld-oy num-oy s/offset/y
		set-slider sld-blur num-blur s/blur
		set-slider sld-spread num-spread s/spread
		sw-shadow/color: s/color
		pick-swatch lab/swatch
	]

	sync-controls: function [
		"Shows lab in the controls, from its first shadow"
	][
		sw-fill/color: lab/fill
		sw-pen/color: lab/pen
		sw-bg/color: lab/bg
		set-slider sld-lw num-lw lab/line-width
		shape-list/selected: lab/shape
		lab/current: 1
		sh-list/selected: 1
		sync-shadow
	]

	parse-preset: function [
		"Background, fill, pen, line width and shadows of a preset"
		spec	[block!]
		return:	[object!]
		/local c o b n
	][
		p: object [
			bg:			none
			fill:		none
			pen:		none
			width:		0
			shadows:	make block! 3
		]
		color: [set c tuple! | set c word! (c: get c)]
		parse spec [
			any [
				'bg color (p/bg: c)
				| 'fill color (p/fill: c)
				| 'pen color set n integer! (
					p/pen: c
					p/width: n
				)
				| 'shadow set o pair! set b integer! set n integer! color (
					s: make default-shadow [on?: yes]
					s/offset: o
					s/blur: b
					s/spread: n
					s/color: c
					append p/shadows s
				)
					opt ['inset (s/inset?: yes)]
			]
		]
		p
	]

	apply-preset: function [
		"Loads a preset into lab and the controls"
		spec	[block!]
	][
		p: parse-preset spec
		lab/bg: p/bg
		lab/fill: p/fill
		lab/pen: p/pen
		lab/line-width: max p/width shapes/(lab/shape * 3)
		repeat i 3 [set lab/shadows/:i values-of any [p/shadows/:i default-shadow]]
		sync-controls
		update-lab
	]

	match-preset: function [
		"Index of the preset giving lab's fill, pen and shadows, or none"
		return:	[integer! none!]
	][
		mine: make block! 3
		foreach s lab/shadows [
			if s/on? [append mine s]
		]
		repeat i (length? presets) / 2 [
			p: parse-preset presets/(i * 2)
			width: max p/width shapes/(lab/shape * 3)			;-- as apply-preset sets it
			if all [
				p/shadows = mine
				p/fill = lab/fill
				width = lab/line-width
				any [
					zero? width
					p/pen = lab/pen
				]
			][
				return i
			]
		]
		none
	]

	read-code: function [
		"Sets lab and the controls from Draw code: pen, fill, shadows, then the shape; red text: not understood"
		text	[string!]
		/local c n o rest
	][
		blk: attempt [bind load/all text self]					;-- the code may use the lab's words
		found: make block! 3
		pen: lab/pen
		off?: zero? lab/line-width
		width: either off? [1][lab/line-width]
		fill: lab/fill
		color: [set c tuple! | set c word! if (tuple? get/any c) (c: get c)]
		ok?: all [
			block? blk
			parse blk [
				any [
					'pen 'off (off?: yes)
					| 'pen color (
						pen: c
						off?: no
					)
					| 'line-width set n number! (width: to integer! n)
					| 'fill-pen 'off (fill: 255.255.255.255)
					| 'fill-pen color (fill: c)
					| 'shadow 'off (clear found)
					| 'shadow set o [pair! | point2D!] (
						s: make default-shadow [on?: yes blur: 0 color: black]
						s/offset: as-pair round o/x round o/y
						append found s
					)
						opt [set n integer! (s/blur: n) opt [set n integer! (s/spread: n)]]
						opt [color (s/color: c)]
						opt ['inset (s/inset?: yes)]
				]
				copy rest to end
			]
			3 >= length? found
			not error? try [draw 1x1 compose [pen (pen) fill-pen (fill) (rest)]]
		]
		code-area/font/color: unless ok? [200.0.0]
		unless ok? [exit]
		lab/pen: pen
		lab/line-width: either off? [0][width]
		lab/fill: fill
		repeat i 3 [set lab/shadows/:i values-of any [found/:i default-shadow]]
		unless empty? rest [									;-- one command of a listed kind selects it, else Custom
			n: (length? shapes) / 3
			draws: [box circle ellipse triangle line text image polygon arc curve spline shape]
			kinds: [box 2 circle 3 ellipse 4 triangle 5 line 6 text 7 image 8]
			cmds: make block! 2
			foreach v rest [
				if all [
					word? v
					find draws v
				][
					append cmds v
				]
			]
			lab/shape: n
			if 1 = length? cmds [lab/shape: any [select kinds cmds/1 n]]
			p: find rest 'box
			if all [
				lab/shape = 2
				number? p/4
			][
				lab/shape: 1									;-- a corner radius: Rounded box
			]
			either lab/shape = n [
				shapes/(n * 3 - 1): copy rest
				lab/pasted: none
			][
				lab/pasted: unless rest = shapes/(lab/shape * 3 - 1) [copy rest]
			]
		]
		if i: match-preset [
			p: parse-preset presets/(i * 2)
			lab/bg: p/bg										;-- the code has no background: the preset's
		]
		preset-list/selected: i
		sync-controls
		update-lab/keep
	]

	run: func [
		"Opens the lab, set from the first preset"
		/local win
	][
		win: layout [
			title "Shadow Lab"
			style lbl: text 80 right
			style num: text 36
			style sld: slider 180
			style channel: sld extra 0x255
			style swatch: base 44x22 draw swatch-frame on-down [pick-swatch face]

			below
			canvas: base 500x500
			panel [
				origin 0x0
				space 4x0
				across
				code-area: area 476x130 font code-font on-change [read-code face/text]
				base 20x20 glass cursor hand draw copy-icon on-down [
					write-clipboard code-area/text
					face/draw: check-icon
					face/rate: 1
				] on-time [
					face/draw: copy-icon
					face/rate: none
				]
			]
			return

			panel [
				lbl "Preset:" preset-list: drop-list 150 data extract presets 2 select 1 on-change [
					apply-preset presets/(face/selected * 2)
				]
				return
				lbl "Shape:" shape-list: drop-list 150 data extract shapes 3 on-change [
					lab/pasted: none
					lab/shape: face/selected
					lab/line-width: max lab/line-width shapes/(lab/shape * 3)
					set-slider sld-lw num-lw lab/line-width
					update-lab
				]
				return
				lbl "Fill:" sw-fill: swatch
				lbl "Background:" sw-bg: swatch
				return
				lbl "Pen:" sw-pen: swatch
				text 40 "Width" sld-lw: slider 96 extra 0x30 [
					lab/line-width: get-slider face num-lw
					update-lab
				]
				num-lw: num
				return
				text 320 bold "Shadows (up to three)"
				return
				lbl "Shadow:" sh-list: drop-list 60 data ["1" "2" "3"] on-change [
					lab/current: face/selected
					sync-shadow
				]
				ck-on: check 50 "On" [
					lab/shadows/(lab/current)/on?: face/data
					update-lab
				]
				ck-inset: check 60 "Inset" [
					lab/shadows/(lab/current)/inset?: face/data
					update-lab
				]
				return
				lbl "Offset X:" sld-ox: sld extra -60x60 [set-param 'ox face num-ox] num-ox: num
				return
				lbl "Offset Y:" sld-oy: sld extra -60x60 [set-param 'oy face num-oy] num-oy: num
				return
				lbl "Blur:" sld-blur: sld extra 0x120 [set-param 'blur face num-blur] num-blur: num
				return
				lbl "Spread:" sld-spread: sld extra -40x40 [set-param 'spread face num-spread] num-spread: num
				return
				lbl "Color:" sw-shadow: swatch
				return
				text 320 bold "Click a swatch, then set its color (A: 0 = opaque)"
				return
				lbl "R:" sld-r: channel [set-channel 1 face num-r] num-r: num
				return
				lbl "G:" sld-g: channel [set-channel 2 face num-g] num-g: num
				return
				lbl "B:" sld-b: channel [set-channel 3 face num-b] num-b: num
				return
				lbl "A:" sld-a: channel [set-channel 4 face num-a] num-a: num
			]
		]
		lab/swatch: sw-shadow
		apply-preset presets/2
		view win
	]
]

shadow-lab/run
