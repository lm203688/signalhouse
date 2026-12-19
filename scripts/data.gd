extends RefCounted
## Static content for Hidden Ones: The Signal House.
## Story, cast, six chapters, twenty-four 7x7 lamp boards and two endings.

const LevelData = preload("res://scripts/level_data.gd")

const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const OPEN_NEEDED := 4
const GRID := 7
const CELLS := 49

const STORE_COPY := {
	"tagline": "Every lamp keeps a shadow of the night it burned.",
	"line": "A story-rich lamp-signal mystery at Cinder Point",
}

const CHARACTERS := {
	"clara": {
		"name": "CLARA WRAY",
		"role": "Admiralty signals clerk - Thomas Wray's sister",
		"bio": "Twenty-nine. Clara was a junior signals clerk at the Admiralty when her brother Thomas, night lamp-man at Cinder Point, drowned in the wreck of the Maid of Rye on 3 November 1928. The Board of Trade inquiry read the station log and declared that Lamp-man Wray had left the starter bank dark. Clara knew the hand that signed that log was not her brother's. She taught herself switch ledgers, weather charts and the Admiralty code, and has spent three years waiting for a night that could clear his name. Last week a brass switch key arrived in a solicitor's envelope with a slip in Thomas's hand: TWENTY-FOUR LAMPS. ALL MUST BURN.",
		"coat": Color(0.10, 0.18, 0.22),
		"skin": Color(0.94, 0.81, 0.69),
		"hair": Color(0.44, 0.22, 0.13),
		"hat": Color(0.14, 0.28, 0.32),
		"color": Color(0.56, 0.86, 0.92),
	},
	"pike": {
		"name": "ALDOUS PIKE",
		"role": "Relief keeper - Twenty-six years on the lamp floor",
		"bio": "Forty-nine. Aldous Pike has trimmed wicks and wound clockwork at Cinder Point since he was a boy of twenty-three. On the night of the wreck he was on the lamp floor with Thomas Wray until a clerk from the Harbour Board sent him down to the oil cellar with a requisition slip. He came back to find every starter switch pulled down and the station silent. At the inquiry he was told his own name would be struck from the coast register if he contradicted the log. He has kept his brass watch key and his silence ever since - until Clara Wray walked in out of the rain.",
		"coat": Color(0.24, 0.16, 0.12),
		"skin": Color(0.88, 0.73, 0.60),
		"hair": Color(0.16, 0.13, 0.12),
		"hat": Color(0.34, 0.20, 0.12),
		"color": Color(0.98, 0.68, 0.40),
	},
	"muriel": {
		"name": "DR. MURIEL FEN",
		"role": "Coast medical officer - Keeper of the true casualty roll",
		"bio": "Forty-two. Dr. Fen was the coast medical officer who waited on the shingle the night the Maid of Rye broke on Cinder Shoal. Nine men were brought in; she wrote down every name and the time each was taken from the water. The Harbour Board's report later listed seven dead and called the night a terrible accident in a sudden squall. Muriel kept the original roll, the weather-glass readings and a torn manifest page found in the mate's oilskin. She has attended every anniversary service at the signal house, and tonight she has brought the file in her doctor's bag.",
		"coat": Color(0.15, 0.24, 0.23),
		"skin": Color(0.95, 0.84, 0.74),
		"hair": Color(0.15, 0.13, 0.14),
		"hat": Color(0.10, 0.17, 0.18),
		"color": Color(0.64, 0.90, 0.78),
	},
	"craye": {
		"name": "SIR EDMUND CRAYE",
		"role": "Chairman of the Harbour Board - Owner of the Craye Steam Line",
		"bio": "Fifty-eight. Sir Edmund was a shipping magnate before he was a knight, and Chairman of the Harbour Board before he was either. His tramp steamer Grey Heron ran the Cinder coast without lights on the night of 3 November 1928, carrying a cargo of untaxed spirits and a sealed hold of rifles for a foreign buyer. To keep the coastguard signal book clear, he ordered Cinder Point darkened for forty minutes and paid a clerk to rewrite the watch log. Nine men of the Maid of Rye paid for that order. At a quarter past one this morning he will arrive with a Board of Trade inspector and a photographer to open the station as a museum.",
		"coat": Color(0.14, 0.15, 0.19),
		"skin": Color(0.88, 0.76, 0.64),
		"hair": Color(0.62, 0.60, 0.58),
		"hat": Color(0.09, 0.10, 0.14),
		"color": Color(0.94, 0.78, 0.48),
	},
}

const ENDINGS := {
	"develop": {
		"title": "LIGHT THE SIGNAL HOUSE",
		"sub": "Every lamp burns where the sea can see.",
		"body": "At 1:15 Clara opens the master switch and lets the Great Lamp take the current. The twenty-four lamp boards burn behind their glass as the inspector, the photographer and Sir Edmund Craye come up the lamp floor. Clara sets the watch log, the torn manifest, the nine names and the weather glass on the chart table, one beside the other, and Aldous Pike throws his own brass key down on the paper. Dr. Fen reads every name aloud, and the inspector writes each one in his own hand. Sir Edmund begins to explain a blackout drill, but the signal book shows forty minutes dark and a coastguard telegram that was never sent. Before morning the Board of Trade suspends him, the Grey Heron is detained at the harbour mouth, and Thomas Wray's name is cut back into the register in letters that will not be rubbed out again. The station reopens as a coast watch house with Clara as its keeper of records, Aldous back above the oil cellar, and Dr. Fen keeping the medical log. Every evening they test each lamp together before the sea can see it, and every November the nine men of the Maid of Rye are read aloud from the lamp floor. ALL LAMPS BURNING.",
	},
	"dark": {
		"title": "DARKEN THE SIGNAL HOUSE",
		"sub": "A true light can wait for the right hands to raise it.",
		"body": "At 1:15 Clara holds the master switch down and lets the signal house stay dark. The twenty-four boards go dim one by one, and the watch room keeps its silence. Sir Edmund Craye arrives with the inspector, the photographer and a printed speech; he cuts the museum ribbon himself and declares the old station preserved to the credit of the Harbour Board. Clara, Aldous and Dr. Fen carry the watch log, the manifest, the nine names and the weather glass out through the oil cellar door in a lamp-wick crate. They do not give the story to the men who already have a sound it will spoil. Instead they send it to an Admiralty signals officer who once taught Clara how to read a faulty ledger, and to a solicitor in London who has wanted a reason to look at Sir Edmund's telegram bills. For a winter the signal house stays dark and the town remembers nine men instead of seven. Then a summons comes, the Board of Trade reopens the wreck inquiry, and the truth is read into the record under oath. In its own time the signal house is lit again by hands that have nothing to hide. Until then the lamps wait. THE LIGHT WAITS.",
	},
}

const CHAPTERS := [
	{
		"num": "I",
		"title": "The Watch Room",
		"room": "The Watch Room - 11:40 p.m.",
		"tint": Color(0.045, 0.080, 0.110),
		"accent": Color(0.56, 0.86, 0.92),
		"intro": [
			["narrator", "The last mail motor-coach leaves Clara Wray at Cinder Point in a rain that tastes of salt. The signal house stands on the ridge above the shoal, its watch room dark, its brass lamp tower black against a sky the colour of old iron. At 1:15 a.m. Sir Edmund Craye will open the station as a museum with an inspector, a photographer and the county paper. In the morning edition, the accident of 3 November 1928 will be printed exactly as the Harbour Board has always told it."],
			["clara", "Three years ago tonight my brother Thomas stood in this watch room. The inquiry said he left every lamp dark and went to sleep. Thomas could tell a dying battery by its smell. This brass switch key came to me last week wrapped in a page from his own watch-book, with four words in his hand: TWENTY-FOUR LAMPS. ALL MUST BURN."],
			["pike", "Miss Wray. I am Aldous Pike - relief keeper, twenty-six years on this lamp floor. I was standing beside your brother until a clerk sent me down to the oil cellar. When I came back up the starter bank was down and the station was silent. They told me to sign a quiet statement or lose my berth. I have regretted the signature more than the berth."],
			["clara", "Then we wake the boards one by one. Each board is seven times seven signal lamps. Press a lamp and it turns over together with the four lamps beside it - a cross of light, or a cross of darkness. The board is whole when all forty-nine burn again. The first switch bank is right in front of us."],
		],
		"choice": {
			"prompt": "Behind the fourth starter board hangs a tin of lamp oil with the Board's own seal unbroken, and beside it a brass pull marked WATCH ROOM. If you raise the watch-room lamps now, every window along the ridge lights up and the night constable on the coast road will see the old station awake. If you keep them dark, no one will know anyone has come up to the ridge tonight.",
			"left": {
				"label": "LIGHT THE WATCH ROOM",
				"desc": "Raise the watch-room bank and let Cinder Point see the station burning again. The constable at the crossroads will notice a light where none has been for three years.",
			},
			"right": {
				"label": "KEEP THE WATCH DARK",
				"desc": "Leave the watch-room bank down and work by your hand lamp. The ridge sleeps, the constable turns home, and Sir Edmund's ceremony stays a surprise.",
			},
		},
		"outro": {
			"develop": [
				["pike", "There she glows. Twenty-six years I have waited to see those panes lit and it still gives my chest a turn. Look - a lantern on the coast road has stopped. Someone has seen us."],
				["narrator", "Across the rainy yard the watch-room windows throw long gold bars on the shingle. Far down the coast road a constable's lamp halts, turns toward the ridge, and begins to climb."],
			],
			"dark": [
				["pike", "Quiet as a closed church. No harm in that, for now. The constable will walk his beat and never look up."],
				["narrator", "You draw the blackout curtain across the watch room. Above the yard the tower stays a dark finger against the clouds, but your own hand lamp finds a fresh smear of grease on the starter bank."],
			],
		},
	},
	{
		"num": "II",
		"title": "The Oil Cellar",
		"room": "The Oil Cellar - 12:02 a.m.",
		"tint": Color(0.085, 0.075, 0.050),
		"accent": Color(0.98, 0.76, 0.42),
		"intro": [
			["narrator", "A steep stone stair drops from the watch room into the oil cellar, where the big copper reservoir feeds every lamp in the tower through glass sight-tubes. The air is thick with paraffin and cold iron. One sight-tube has been drained to its lowest mark; the rest stand full and bright. Someone turned the main cock here on the night of the wreck and has never turned it back."],
			["pike", "That is the Craye line. On the night the Maid of Rye struck, a Board clerk came down here behind me with a paper that said DRAIN FOR INSPECTION. I was kept counting tins until I heard the station go quiet upstairs. Forty minutes, Miss Wray. Forty minutes with the lamps dry."],
			["clara", "Every wick in the tower draws from this one copper belly. Drain it for forty minutes and no keeper on earth can keep the Great Lamp lit, no matter what the log says he did. The clerk needed the lamps dark, and he needed a lamp-man's name to hang the dark on."],
			["muriel", "Miss Wray - Dr. Muriel Fen, coast medical officer. I was on the shingle the night they brought the Maid of Rye in. Seven was the number the Board printed. I counted nine, and I have the nine names in my bag. If the lamps were dry by order, then every line of that report is a lie."],
		],
		"choice": {
			"prompt": "Behind the fourth oil board a row of reserve cocks leads to the lantern room and the harbour signal lamps along the pier. Open the reserve now and every lamp along Cinder Pier will burn bright again before the harbour master has finished his supper. Leave them sealed and only this house knows its oil has been returned.",
			"left": {
				"label": "OPEN THE RESERVE COCKS",
				"desc": "Turn the reserve cocks and send oil back down to the pier lamps. The harbour will see Cinder Point burning and will send a man up the hill to ask why.",
			},
			"right": {
				"label": "SEAL THE RESERVE COCKS",
				"desc": "Close the reserve and keep the oil in this house. The pier sleeps dark and no one comes up the ridge to interrupt your work.",
			},
		},
		"outro": {
			"develop": [
				["muriel", "Look at the sight-tubes on the pier line - full to the neck. The harbour master's boy has already rung the bell. Somebody is coming to ask what Cinder Point is doing with its oil."],
				["narrator", "Through the cellar grating a chain of tiny gold flames creeps down the pier, lamp by lamp. The rain hisses on the hot glass chimneys and the harbour bell begins to toll, slow and puzzled."],
			],
			"dark": [
				["pike", "Sealed tight. The pier can sleep. A lamp is a loud thing, Miss Wray, and we have quiet work to do."],
				["narrator", "You lay your palm flat on the cold copper belly of the reservoir. Behind its glass the oil stands still and full. Above you the dark station waits like a held breath."],
			],
		},
	},
	{
		"num": "III",
		"title": "The Clockwork Gallery",
		"room": "The Clockwork Gallery - 12:24 a.m.",
		"tint": Color(0.060, 0.085, 0.075),
		"accent": Color(0.66, 0.90, 0.72),
		"intro": [
			["narrator", "A narrow gallery circles the tower behind thick glass, packed with brass wheels: the weight train, the striking train and the slow escapement that turns the great lens once every ten seconds. The weights hang high tonight. Every gear is freshly oiled, though the station has been closed three years. On the gallery wall hangs a clockwork card: WOUND FOR THE CEREMONY - DO NOT TOUCH."],
			["clara", "This is Thomas's hand on the winding card. He serviced the clockwork himself. See here - a second card beneath it, dated the day of the wreck, says the striking train was stopped at 23:42. One hour and eight minutes before the Maid of Rye struck. The clock was stopped before the lamps went dark."],
			["pike", "I heard the strike die that night. I thought the weight had jammed. But a keeper's hand could stop it with one pin, and a Harbour Board clerk knew exactly which wheel to touch because he had been shown it the week before."],
			["muriel", "A stopped clock cannot ring the fog signal. No bells, no clockwork hammer on the tower cupola, no warning over the water. The Maid of Rye came in blind and the station could not cry out. That is not negligence, Miss Wray. That is a trap set with a clock."],
		],
		"choice": {
			"prompt": "On the fourth clockwork board the weight brake is tied with a fresh red seal. Release the gallery clock and every coast watch house from Cinder Point to Gray Ness will hear the bell train strike the quarter-hour again, with an empty station's silence between the strokes. Hold it and the night remains as quiet as Sir Edmund planned.",
			"left": {
				"label": "START THE CLOCKWORK",
				"desc": "Loose the brake and let the striking train ring across the coast. Telegraph operators along the line will look up from their keys at the first stroke from a silent tower.",
			},
			"right": {
				"label": "LET THE WEIGHTS SLEEP",
				"desc": "Keep the brake pinned. The gallery stays silent and the coast hears nothing but weather until you are ready to speak.",
			},
		},
		"outro": {
			"develop": [
				["pike", "Hark that! The quarter-hour bell, and every dog from the shingle to the station road howling back at it. There will be telegraph keys clicking all along the coast before the half-hour."],
				["narrator", "The brass hammer swings out and strikes the cupola bell. The note rolls away over the black water of Cinder Shoal, where nine men were counted dead instead of forgiven."],
			],
			"dark": [
				["clara", "Let them sleep. A bell rings for everyone; I want to choose who hears the first stroke."],
				["narrator", "You slide the pin back into the brake wheel. The great weights hang motionless on their cables, and the gallery is filled with the small dry ticking of a clock that is not allowed to speak."],
			],
		},
	},
	{
		"num": "IV",
		"title": "The Relay Floor",
		"room": "The Relay Floor - 12:45 a.m.",
		"tint": Color(0.055, 0.070, 0.105),
		"accent": Color(0.82, 0.74, 0.98),
		"intro": [
			["narrator", "Below the watch room lies the relay floor: forty-nine relay posts in a copper matrix, each one feeding a lamp in the tower. The floorboards are scattered with new wire clippings. One bridge has been soldered by a careless hand, its coil cut clean through with pliers. In the corner stands a workbench with a bottle of ink and a discarded pen nib."],
			["clara", "This is where he wrote it. A clerk came down here at midnight and cut the coil on the Great Lamp circuit, then wrote in the watch log that Lamp-man Wray had pulled the starter bank himself. The ink on the log is the same blue-black as this bottle. Thomas wrote with pencil."],
			["muriel", "I have the weather glass from that night. Glass falling steady, no sudden squall at all. The Board report called it a terrible accident in a sudden squall. Sir Edmund, I think, is the squall."],
			["pike", "The Board's clerk left a tinned copper tag in the relay box. It is stamped GREY HERON - CLEAR PASSAGE 3 NOV. That was the other ship. Sir Edmund's tramp steamer went through the Cinder channel dark, without a lamp on the station to record her."],
		],
		"choice": {
			"prompt": "At the fourth relay board the main copper bus runs straight to the harbour telegraph room. Throw it and every relay on the floor will chatter the old call sign down the line to the coastguard station at Gray Ness. Hold it down and the only record of the night stays in your pocket.",
			"left": {
				"label": "THROW THE RELAYS",
				"desc": "Close the bus and send the Cinder Point call sign over the line. A duty operator at Gray Ness will answer, and from that moment the station is no longer silent.",
			},
			"right": {
				"label": "HOLD THE RELAYS DOWN",
				"desc": "Keep the bus open. No sound leaves the tower, and the first official man to hear the truth will be the inspector you choose to show it to.",
			},
		},
		"outro": {
			"develop": [
				["clara", "The relay posts are singing. Listen - Gray Ness is answering. Three short, three long. They thought Cinder Point was dead."],
				["narrator", "The copper matrix hums along the bench like a plucked wire. On the harbour line the telegraph sounder begins to click out the old call sign, over and over, into the storm."],
			],
			"dark": [
				["pike", "Dead as before. Still, I like the feel of these relays under my thumb. They will speak when the time comes."],
				["narrator", "You wipe a smear of new solder from the main bus with your sleeve. Beyond the relay floor the station is a dark hull on the ridge, every wire full of a voice it has not yet been allowed to use."],
			],
		},
	},
	{
		"num": "V",
		"title": "The Chart Store",
		"room": "The Chart Store - 1:00 a.m.",
		"tint": Color(0.085, 0.060, 0.075),
		"accent": Color(0.98, 0.64, 0.58),
		"intro": [
			["narrator", "The chart store smells of turpentine and wet oilskin. Rolled charts lean in their racks, and on a long table lies the station's signal book, its spine broken and several leaves razored out. Beside it sits a doctor's bag and a lamp-wick crate that Pike has dragged up from the cellar. The clerk's blue-black ink has bled through one surviving leaf."],
			["muriel", "Here is the leaf he missed. It is the coastguard passage for the night of 3 November 1928. The Maid of Rye was sighted at 23:50 off Cinder Shoal, then the station log has no entry until 00:30. Thirty-nine minutes of nothing in the middle of a storm. They even listed the dead as seven, when I counted nine at the water's edge."],
			["clara", "Run your finger over the paper. You can feel where the clerk pressed too hard with the pen: he copied the words of Thomas's entries onto a fresh page and dated it with a year he was not here. The paper has the Board's blue rule. The watch book is grey. My brother wrote on grey."],
			["pike", "I can put the last piece in, Miss Wray. I was sent down to the cellar by a man who said the inspector needed the oil counted. I never saw an inspector that night. I only saw his clerk. He was young, in a new overcoat, and he had a grey watch book under his arm."],
		],
		"choice": {
			"prompt": "A wall telephone hangs by the chart-store door, still connected to the coastguard line at Gray Ness. Lift it and the watch officer will hear your voice and the signal book can be read to him page by page before Sir Edmund's motor reaches the yard. Leave it on the hook and the proof goes to the inspector who is already on his way.",
			"left": {
				"label": "READ THE BOOK ALOUD",
				"desc": "Lift the receiver and read the signal book to the Gray Ness watch officer. A second official record will exist before Sir Edmund can deny the first one.",
			},
			"right": {
				"label": "POCKET THE BOOK",
				"desc": "Hang up the receiver and slip the leaf into Dr. Fen's bag. The whole file will meet the inspector on the lamp floor at the moment you choose.",
			},
		},
		"outro": {
			"develop": [
				["muriel", "Listen to the deckhouse telegraph as you read. The Gray Ness watch officer is taking it down word for word. We have made a rope with two ends, Miss Wray."],
				["narrator", "The telephone receiver crackles. On the table the signal book lies open and every razored gap has been filled by your voice. Outside, a motor car carrying a photographer passes the gatepost and begins the climb up the ridge."],
			],
			"dark": [
				["clara", "Not on a wire. A wire can be cut. Ink and paper I can carry myself."],
				["narrator", "You wrap the torn leaf in oilcloth and lay it beside the nine names in Dr. Fen's bag. The telephone on the wall stays silent, its bell-pull trembling in the draught from the door."],
			],
		},
	},
	{
		"num": "VI",
		"title": "The Great Lamp",
		"room": "The Great Lamp - 1:12 a.m.",
		"tint": Color(0.060, 0.080, 0.100),
		"accent": Color(1.00, 0.82, 0.52),
		"intro": [
			["narrator", "At the top of the tower the lantern room is all glass and cold wind. The Great Lamp stands in the centre, its bronze frame worked with a hundred mirrors, its main coil cut until tonight. Below, a motor car has stopped in the gravel yard. A photographer is unpacking a flash tray. The inspector's lantern swings across the gate. Beside the lens, drawn in pencil on the brass, is a line in Thomas Wray's hand: ALL MUST BURN."],
			["craye", "Miss Wray. I was told a signals clerk had come up from London. I did not expect Thomas's sister. Your brother left this station dark, and nine good sailors drowned. I am here to open this house as a memorial. Be sensible. Step aside for the photographer."],
			["clara", "Nine men, Sir Edmund. Not seven. The Maid of Rye was sighted at 23:50 and your station wrote nothing for thirty-nine minutes. Your clerk drained the oil, stopped the clock and cut this coil. Then he copied my brother's hand into a grey watch book with the Board's blue ink. Here are the nine names, the weather glass and the tag stamped GREY HERON - CLEAR PASSAGE."],
			["muriel", "The inspector is on the stairs. Whatever you do with the Great Lamp, do it now, with the photographer's flash ready and the morning paper waiting at the gate."],
		],
		"choice": {
			"prompt": "1:14 a.m. The master switch is under your hand. Behind you twenty-four lamp boards glow. Throw the switch and the Great Lamp turns its beam across Cinder Shoal in front of the inspector, the photographer and Sir Edmund, and every ship at sea will see the station burning. Hold it down and carry the whole file out through the cellar to a court that can see the record before Sir Edmund can touch it.",
			"left": {
				"label": "LIGHT THE GREAT LAMP",
				"desc": "Throw the master switch and let the Great Lamp sweep the shoal in front of the inspector, the reporter and Sir Edmund Craye. Let the whole coast read the truth in light.",
			},
			"right": {
				"label": "KEEP THE GREAT LAMP DARK",
				"desc": "Hold the switch down and take the watch log, the nine names and the manifest away through the cellar. Let the signal house stay dark until a court orders the light.",
			},
		},
		"outro": {
			"develop": [
				["craye", "Who gave you authority to touch that switch? Inspector, I demand you stop this at once! There has been no inquiry, no -"],
				["narrator", "The Great Lamp turns under Clara's hand with a sound like a great bronze bell. The twenty-four boards blaze behind the glass, every lamp bright, every shadow of that night burned out of them."],
			],
			"dark": [
				["craye", "A wise decision, Miss Wray. The inspector will see a quiet station and a fitting memorial. There is a place for you in the Board's archive, I am sure."],
				["narrator", "You keep your hand on the cold switch and let the lens stay dark. Behind you Dr. Fen closes her bag, Pike lifts the wick crate, and below the tower the gravel yard waits for a ribbon to be cut."],
			],
		},
	},
]

const LEVEL_AFTER = [
	"The First Lamp catches. In the socket beneath it lies a slip of watch-book paper in Thomas's pencil: 'Lamp 1 tested at 23:38. All oil fresh.'",
	"The Dead Switch moves. A fresh twist of copper wire is caught in its contacts; someone promised himself the circuit would look broken from the front and be whole from behind.",
	"The Watch-Bill rises. Nine names are entered in Thomas's hand for the middle watch, and none of them is a Board clerk's.",
	"The Brass Key turns. Its shank carries the Harbour Board crest and the tiny number 4 - not a keeper's key at all.",
	"The Dry Wick blackens. It was trimmed a week ago and never lit; the wick is short and new, left ready for an inspection that never came.",
	"The Sieve Lamp clears. Inside its brass filter sits a bead of clean paraffin, dated by its smell to a fresh tin from the Board's own stores.",
	"The Oil Gauge steadied. The needle quivers at the full mark, and a chalk tick beside it reads '23:55 - PIKE SENT BELOW'.",
	"The Blackened Lens wipes clean. Behind it, scratched into the brass rim with a pin: 'THEY STOPPED THE CLOCK FIRST.'",
	"The Clock Weight rises. On its side a fresh red paint mark reads 'CEREMONY - WIND AGAIN'. Nobody wound anything in November 1928.",
	"The Striking Train rings once. The hammer is bright on its face, as if it had been stopped in the middle of a stroke and held there by a pin.",
	"The Slow Escapement ticks. A drop of blue-black ink has dried on the brass pivot; clerks carry ink, keepers carry graphite.",
	"The Index Wheel settles. The station date-wheel shows a small tooth filed flat - someone wanted a fresh page without leaving the old date visible.",
	"The Copper Bus warms. Under its insulation a strip of new solder shines; the Great Lamp circuit was cut by a hand in a hurry.",
	"The Sodered Bridge glows. On its underside someone has scratched 'GREY HERON - CLEAR PASSAGE 3 NOV' with a Board penknife.",
	"The Relay Board wakes. Post number nine clicks twice, the way it used to click when the Maid of Rye's look-out called in her position.",
	"The Cut Coil spits a clean blue spark. In the waste bin below are coiled copper clippings and a discarded Board ink bottle.",
	"The Torn Signal Book opens. The surviving leaf has the coastguard position at 23:50 and then a hole where thirty-nine minutes should be.",
	"The Pencil Slip drops out. It reads 'I did not leave this desk. A.P. - keep the key, they cannot change a key.'",
	"The Spare Battery hums. Its charge is full; the board of the lamps stood ready and was shut down from outside.",
	"The Oil-Stained Register lies open. The oil delivered in October 1928 is listed by the barrel, and every seal is unbroken on the bill.",
	"The Watchman's Chair is pushed in. Under the seat is a folder marked 'BOARD OF TRADE INSPECTION 4 NOV' - a room prepared for an inspector before the wreck was even reported.",
	"The Inspector's Lantern throws its beam across the boards. He has climbed the tower early and is counting the lamps one by one.",
	"The Nine Names burn out in the glass. Every one is complete now: seven printed in the Board report, and two more that were only ever written by Dr. Fen.",
	"The Great Lamp turns in its cradle. All twenty-four boards answer together, one bright ring from the watch room to the sea.",
]

const LEVEL_STORY = [
	{"name": "The First Lamp", "cast": ["clara", "pike"], "line": ["narrator", "Each board is seven by seven signal lamps. The dark lamps are the ones that have to answer. Press any lamp to flip it and its four neighbours up, down, left and right. Every board is whole again when all forty-nine burn."]},
	{"name": "The Dead Switch", "cast": ["clara", "pike"], "line": ["pike", "That starter switch was tested the week before the wreck. See the copper bright at the back, Miss Wray? A dead switch does not leave a shine like a new penny. Someone made it look dead from the front."]},
	{"name": "The Watch-Bill", "cast": ["clara", "pike"], "line": ["clara", "Whoever held this watch entered nine men for the middle watch. Only one lamp-man signed it: Thomas, in pencil. A clerk from the Board would never use a pencil."]},
	{"name": "The Brass Key", "cast": ["clara", "pike"], "line": ["pike", "Four keys open this station: two keepers', one in the watch room, and the master. That one bears the Harbour Board crest. Your brother never carried it."]},
	{"name": "The Dry Wick", "cast": ["clara", "pike"], "line": ["pike", "Dry as last week's bread. And short, trimmed fresh. A wick is the first thing a lamp-man changes before an inspection. Someone prepared these lamps to be admired by daylight, not to burn in a storm."]},
	{"name": "The Sieve Lamp", "cast": ["clara", "muriel"], "line": ["clara", "The paraffin in this filter is clean and new. Dr. Fen, you said the Board report claimed the oil was exhausted and dirty. It cannot have been both dirty and fresh."]},
	{"name": "The Oil Gauge", "cast": ["clara", "pike"], "line": ["pike", "Full to the mark. The clerk's chalk tick is still on the brass: 23:55 - sent below. That is my own name he shortened, or thought he could."]},
	{"name": "The Blackened Lens", "cast": ["clara", "muriel"], "line": ["muriel", "Scratched with a pin on the inside of the rim, where only a keeper could reach it. YOUR BROTHER KNEW, Clara. He knew a clerk had been at the clock before the lamps went dark."]},
	{"name": "The Clock Weight", "cast": ["clara", "pike"], "line": ["pike", "Fresh red paint on a weight that has not been wound in three years. Somebody wound this train for a ceremony and never meant it to strike in the storm."]},
	{"name": "The Striking Train", "cast": ["clara", "muriel"], "line": ["clara", "The hammer is caught raised with a pin through its stem. The clock was not broken, Dr. Fen. It was held still. There is a difference, and the difference has a name."]},
	{"name": "The Slow Escapement", "cast": ["clara", "pike"], "line": ["pike", "Blue-black ink on the pivot. That is a clerk's ink, not lamp oil. A man in a new overcoat stood precisely here and stopped the hour with his own hand."]},
	{"name": "The Index Wheel", "cast": ["clara", "muriel"], "line": ["muriel", "One tooth filed flat so the date-wheel would jump to 4 November before the station was ready. You do not file a wheel for a museum. You file it for a record you intend to change."]},
	{"name": "The Copper Bus", "cast": ["clara", "pike"], "line": ["pike", "New solder, still pink at the edge. The Great Lamp was cut out of the circuit with pliers and a soldering iron while I was counting oil tins down in the cellar."]},
	{"name": "The Sodered Bridge", "cast": ["clara", "muriel"], "line": ["clara", "Here is a second ship's name on a Harbour Board tag. The Grey Heron went through the Cinder channel at midnight while every lamp on this ridge was down."]},
	{"name": "The Relay Board", "cast": ["clara", "pike"], "line": ["pike", "Hear that click? Post nine used to answer the lookout on the Maid of Rye. Somebody has tied it off so the station could not even hear her call in sight."]},
	{"name": "The Cut Coil", "cast": ["clara", "muriel"], "line": ["muriel", "A clean shear, not a burn. Lamps fail with smoke and heat; a coil cut with pliers fails quietly. That is how an engineer would tell it, and that is how the inspector will hear it."]},
	{"name": "The Torn Signal Book", "cast": ["clara", "pike"], "line": ["narrator", "The coastguard leaf is whole until the middle watch, and then it is not. Thirty-nine minutes have been razored away, and the edge of the razor is still bright on the paper."]},
	{"name": "The Pencil Slip", "cast": ["clara", "pike"], "line": ["pike", "That is my own answer to the Board. Keep the key, I wrote. They cannot change a key. And they could not - they only changed the man who held it."]},
	{"name": "The Spare Battery", "cast": ["clara", "muriel"], "line": ["clara", "The spare cells are charged to the top. Even if the oil had failed, this station had current to burn every lamp in the tower for six hours. They were never out of power."]},
	{"name": "The Oil-Stained Register", "cast": ["clara", "pike"], "line": ["pike", "Every barrel sign-off is mine from the autumn quarter, and every one is complete. Forty tins delivered and forty accounted. The oil did not run dry, Miss Wray. It was drained by order."]},
	{"name": "The Watchman's Chair", "cast": ["clara", "muriel"], "line": ["muriel", "A folder marked for an inspection on 4 November, the morning after the wreck. They were preparing a tidy station before they knew there would be nine bodies to tidy away."]},
	{"name": "The Inspector's Lantern", "cast": ["clara", "craye"], "line": ["craye", "Miss Wray. I hear you have been opening cupboards. The inspector is only one flight of stairs below you. I suggest you consider what a lamp-man's sister can prove against a knight of the Board."]},
	{"name": "The Nine Names", "cast": ["clara", "muriel"], "line": ["muriel", "Seven in the printed report, and here are two more in my hand with the times they were taken from the water. If these nine lamps burn together, the coast sees who was left out."]},
	{"name": "The Great Lamp", "cast": ["clara", "pike"], "line": ["clara", "All twenty-four boards answer at once. When the Great Lamp turns, this house stops being a museum of a lie. The only question left is whether the whole coast sees it tonight - or whether a court raises the light later."]},
]


static func chapter(index: int) -> Dictionary:
	return CHAPTERS[clampi(index, 0, CHAPTERS.size() - 1)]


static func level(ci: int, li: int) -> Dictionary:
	var g := clampi(ci * LEVELS_PER_CHAPTER + li, 0, TOTAL_LEVELS - 1)
	var story: Dictionary = LEVEL_STORY[g]
	var raw: Dictionary = LevelData.LEVELS[g]
	return {
		"index": g,
		"number": int(raw["number"]),
		"name": str(story["name"]),
		"cast": story["cast"],
		"line": story["line"],
		"after": LEVEL_AFTER[g],
		"initial": int(raw["initial"]),
		"solution": int(raw["solution"]),
		"par": int(raw["par"]),
	}


static func scene(ci: int, li: int) -> Dictionary:
	return level(ci, li)


static func speaker_name(sid: String) -> String:
	if sid == "narrator":
		return "THE SIGNAL HOUSE"
	if CHARACTERS.has(sid):
		return str(CHARACTERS[sid]["name"])
	return sid.to_upper()


static func speaker_color(sid: String) -> Color:
	if CHARACTERS.has(sid):
		return CHARACTERS[sid]["color"]
	return Color(0.56, 0.86, 0.92)