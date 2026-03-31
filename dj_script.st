"=================================================="
" 1. THE STABLE ENGINE & MOCK SOUNDS "
"=================================================="

Object << #DJEngine
	slots: { #deckA . #deckB };
	package: 'Phausto-Final-Project'.

Object << #MockSound
	slots: { #soundName };
	package: 'Phausto-Final-Project'.

MockSound compile: 'soundName: aString soundName := aString'.
MockSound compile: 'play Transcript show: ''[AUDIO] Playing: '', soundName; cr'.

DJEngine compile: 'initialize
	super initialize.
	Transcript open; clear.
	deckA := MockSound new soundName: ''Deck A (440Hz Sine)''.
	deckB := MockSound new soundName: ''Deck B (330Hz Sine)''.' 
classified: 'initialization'.

DJEngine compile: 'playA deckA play' classified: 'control'.
DJEngine compile: 'playB deckB play' classified: 'control'.
DJEngine compile: 'stop Transcript show: ''[SYSTEM] MASTER CUT''; cr' classified: 'control'.

"=================================================="
" 2. THE NEON INTERFACE (BLOC) "
"=================================================="

BlElement << #DJInterface
	slots: { #engine };
	package: 'Phausto-Final-Project'.

DJInterface compile: 'engine: anEngine engine := anEngine' classified: 'accessing'.

DJInterface compile: 'initialize
	super initialize.
	self constraintsDo: [ :c | c horizontal matchParent. c vertical matchParent ].
	self background: (Color r: 0.02 g: 0.02 b: 0.04). 
	self layout: BlLinearLayout horizontal; padding: (BlInsets all: 40).
	self initializePresenter.' 
classified: 'initialization'.

DJInterface compile: 'initializePresenter
	| d1 d2 mixer |
	d1 := self createDeck: ''NEON DECK A'' color: Color cyan action: [ engine playA ].
	mixer := self createMixer.
	d2 := self createDeck: ''NEON DECK B'' color: Color magenta action: [ engine playB ].
	self addChild: d1; addChild: mixer; addChild: d2.' 
classified: 'initialization'.

DJInterface compile: 'createMixer
	| m b t |
	m := BlElement new 
		constraintsDo: [ :c | c horizontal exact: 160. c vertical matchParent ];
		background: (Color r: 0.05 g: 0.05 b: 0.07);
		border: (BlBorder paint: (Color gray alpha: 0.2) width: 2);
		layout: BlLinearLayout vertical; 
		margin: (BlInsets top: 0 right: 20 bottom: 0 left: 20).
	b := BlElement new size: 100@100; geometry: BlCircleGeometry new; 
		background: (Color red alpha: 0.1); border: (BlBorder paint: Color red width: 2);
		layout: BlFrameLayout new; margin: (BlInsets top: 150 right: 0 bottom: 0 left: 30).
	t := BlTextElement new text: (''STOP'' asRopedText foreground: Color red; bold).
	t constraintsDo: [ :c | c frame horizontal alignCenter. c frame vertical alignCenter ].
	b addEventHandlerOn: BlClickEvent do: [ :e | engine stop ].
	b addChild: t. m addChild: b. ^ m'
classified: 'ui-components'.

DJInterface compile: 'createDeck: aTitle color: aColor action: aBlock
	| d p b l t trailContainer trailHead rotation |
	d := BlElement new 
		constraintsDo: [ :c | c horizontal matchParent. c vertical matchParent ];
		background: (Color r: 0.08 g: 0.08 b: 0.1);
		border: (BlBorder paint: (aColor alpha: 0.3) width: 2);
		layout: BlLinearLayout vertical; padding: (BlInsets all: 30).
	l := BlTextElement new text: (aTitle asRopedText foreground: aColor; bold; fontSize: 18).
	l margin: (BlInsets top: 0 right: 0 bottom: 30 left: 60).
	p := BlElement new 
		constraintsDo: [ :c | c horizontal matchParent. c linear weight: 1 ];
		geometry: BlCircleGeometry new; background: Color black;
		border: (BlBorder paint: (aColor alpha: 0.2) width: 4); 
		margin: (BlInsets top: 0 right: 20 bottom: 40 left: 20);
		layout: BlFrameLayout new.
	trailContainer := BlElement new constraintsDo: [ :c | c horizontal matchParent. c vertical matchParent ].
	trailHead := BlElement new size: 12@12; geometry: BlCircleGeometry new; background: aColor;
		constraintsDo: [ :c | c frame horizontal alignCenter. c frame vertical alignTop. c margin: (BlInsets top: 4) ].
	trailContainer addChild: trailHead. p addChild: trailContainer.
	rotation := 0.
	p enqueueTask: (BlRepeatedTaskAction new 
		delay: 16 milliSeconds;
		action: [ 
			rotation := (rotation + 5) rem: 360.
			trailContainer transformDo: [ :tx | tx rotateBy: rotation ] ]).
	b := BlElement new size: 180@55; geometry: (BlRoundedRectangleGeometry cornerRadius: 8);
		background: (aColor alpha: 0.1); border: (BlBorder paint: aColor width: 2);
		layout: BlFrameLayout new; margin: (BlInsets top: 0 right: 0 bottom: 0 left: 50).
	t := BlTextElement new text: (''PLAY'' asRopedText foreground: aColor; bold).
	t constraintsDo: [ :c | c frame horizontal alignCenter. c frame vertical alignCenter ].
	b addEventHandlerOn: BlClickEvent do: [ :e | aBlock value ].
	b addChild: t. d addChild: l; addChild: p; addChild: b. ^ d' 
classified: 'ui-components'.
