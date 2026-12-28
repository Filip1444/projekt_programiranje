extends RefCounted
## What happens on stage in each scene, played by cutscene.gd.
## "set" is in place before the scene opens. "cues" has one list for every line
## of the same scene in c1/districts/<id>.gd. A number in front is a delay in seconds.
##
## at/ghost, prop, drone, boss   put something on stage
## elsewhere x                   the rest of the scene is in the district named by "then_in"
## go x speed, leap x height     move a runner along the roof or through the air
## drop, glide x y, pose, face   come down from above, float, stand, turn
## cam x zoom speed, jumpcut     move the camera, or cut to another place
## hold, put, pass from to       who has the packet
## halt, freeze, thaw            stop dead; stop and start the life of the city behind them
## collapse/wake who, slip x     fall and lie there, get up again; the packet falls out of the hand
## taken, cutoff                 The H.E.X.A takes the minds of whoever lies there; a radio voice is cut off
## intro who                     the big picture of them, before anybody says this line
## quiet seconds                 nobody says anything for a moment after this line
## still                         with reduced motion the line is one picture, and this is it
## "line": where the roof is on the screen, if not at 520.
## "high": how far the skyline lies below its usual place. "lamplight": lit lamps throw light.
## "hide": a radio voice who is on stage in that scene and needs no screen.

const SCENES := {
	"lowline": {
		"before": {
			"set": [["prop", "transformer", 330], ["prop", "door_lit", 480], ["prop", "aircon", 860], ["prop", "stall", 930], ["prop", "door", 1090], ["at", "vesper", -40], ["cam", 520, 1.0]],
			"cues": [
				[["go", "vesper", 640, 345], ["cam", 640, 1.5, 1.2]],
				[["intro", "vesper"], ["cam", 655, 2.5]],
				[["cam", 640, 2.0], [0.6, "hold", "vesper"], [0.6, "sound", "pickup"]],
				[["cam", 660, 3.0]],
				[["cam", 640, 1.3], ["drone", "eye", 1300, 330], ["glide", "eye", 760, 330, 1.2], [1.0, "pose", "vesper", "crouch"], [3.4, "glide", "eye", -300, 260, 0.7]],
				[["gone", "eye"], ["pose", "vesper", "idle"], ["face", "vesper", -1], ["cam", 625, 2.8]],
				[["face", "vesper", 1], ["cam", 700, 1.4], [3.4, "go", "vesper", 1500, 345], [3.4, "cam", 860, 1.1]]
			]
		},
		"after": {
			"set": [["prop", "awning", 250], ["prop", "door", 400], ["at", "vesper", 500], ["hold", "vesper"], ["boss", 830, "fall"], ["tint", "boss", Color("a497b4")], ["cam", 820, 2.0]],
			"cues": [
				[["sparks", "boss", 30], ["cam", 800, 1.7, 0.8]],
				[["cam", 520, 2.8]],
				[["cam", 640, 1.6]],
				[["cam", 530, 2.6]],
				[["cam", 680, 1.4], [2.6, "go", "vesper", 1400, 345]],
				[["jumpcut", 660, 1.5], ["gone", "boss"], ["at", "vesper", 200], ["go", "vesper", 570, 345], ["prop", "transformer", 980], ["prop", "aircon", 860], ["gone", "awning@250"], ["gone", "door@400"], ["at", "tether", 740, -1], ["drop", "tether"], [0.4, "shake", 2.0], [1.3, "intro", "tether"]],
				[["cam", 640, 2.4]],
				[["cam", 670, 2.6], [3.4, "pass", "vesper", "tether"], [3.4, "sound", "pickup"]],
				[["cam", 610, 2.6]],
				[["cam", 660, 1.6], [0.7, "go", "tether", 1500, 345]]
			]
		}
	},
	"span": {
		"before": {
			"set": [["prop", "winch", 420], ["prop", "girders", 900], ["prop", "barrel", 960], ["prop", "door", 1080], ["at", "tether", 90], ["go", "tether", 690, 345], ["hold", "tether"], ["cam", 520, 1.3]],
			"cues": [
				[["cam", 690, 1.9, 0.9], [2.4, "face", "tether", -1]],
				[["face", "tether", 1], ["cam", 700, 1.7]],
				[["cam", 660, 1.5], [1.2, "ghost", "oren", "oren", 540], [1.5, "ghost", "ines", "ines", 595], [1.8, "ghost", "hollis", "hollis", 745, -1], [2.1, "ghost", "greta", "greta", 800, -1], [2.4, "ghost", "pip", "pip", 855, -1]],
				[["cam", 690, 1.8]],
				[["cam", 690, 2.3], [0.8, "vanish", "oren"], [1.2, "vanish", "pip"], [1.6, "vanish", "ines"], [2.0, "vanish", "greta"], [2.4, "vanish", "hollis"]],
				[["cam", 690, 2.0, 0.6]],
				[["cam", 760, 1.3], [2.2, "go", "tether", 900, 345], [2.9, "leap", "tether", 1500, 190, 520]]
			]
		},
		"after": {
			"set": [["prop", "girders", 330], ["prop", "barrel", 390], ["at", "tether", 500], ["hold", "tether"], ["boss", 850, "stagger"], ["cam", 830, 1.5]],
			"cues": [
				[["sparks", "boss", 30], ["shake", 3.0], [1.4, "pose", "boss", "fall"], [1.4, "shake", 9.0], [1.4, "sound", "drone_down"], [1.4, "sparks", "boss", 40]],
				[["cam", 520, 2.6]],
				[["cam", 620, 1.6]],
				[["cam", 520, 2.3]],
				[["at", "hush", 385], ["fadein", "hush", 1.0], ["cam", 440, 2.4], [0.5, "face", "tether", -1], [0.9, "intro", "hush"]],
				[["cam", 450, 2.6]],
				[["cam", 445, 2.8], [3.0, "pass", "tether", "hush"], [3.0, "sound", "pickup"], [4.0, "go", "hush", 1500, 345]]
			]
		}
	},
	"signal_ward": {
		"before": {
			"set": [["prop", "door_lit", 760], ["prop", "door_lit", 840], ["prop", "door_lit", 920], ["prop", "door_lit", 1000], ["prop", "mast", 330], ["prop", "kiosk", 690], ["at", "hush", 520], ["hold", "hush"], ["cam", 560, 1.2]],
			"cues": [
				[["cam", 560, 1.7, 1.0]],
				[["go", "hush", 635], ["cam", 660, 2.6]],
				[["cam", 800, 1.7], [0.9, "swap", "door_lit@760", "door"], [1.7, "swap", "door_lit@840", "door"], [2.4, "swap", "door_lit@920", "door"], [3.1, "swap", "door_lit@1000", "door"]],
				[["cam", 690, 2.3, 0.8], [1.2, "alpha", "hush", 0.55], [3.2, "alpha", "hush", 1.0]],
				[["cam", 660, 2.0]],
				[["cam", 630, 2.8], [0.8, "alpha", "hush", 0.35], [3.0, "alpha", "hush", 1.0]],
				[["cam", 660, 1.9]],
				[["cam", 630, 3.0], [0.6, "alpha", "hush", 0.3], [1.5, "alpha", "hush", 0.9], [2.2, "alpha", "hush", 0.2], [3.6, "alpha", "hush", 1.0]],
				[["cam", 700, 1.6]],
				[["face", "hush", 1], ["cam", 720, 1.8, 1.0], [2.4, "go", "hush", 1500, 345]]
			]
		},
		"after": {
			"set": [["prop", "kiosk", 380], ["prop", "camera", 310], ["at", "hush", 520], ["hold", "hush"], ["boss", 820, "glitch", 400], ["cam", 800, 1.6]],
			"cues": [
				[["sparks", "boss", 20], [1.3, "boss", 820, "down"], [1.3, "shake", 8.0], [1.3, "sparks", "boss", 40], [1.3, "sound", "drone_down"]],
				[["cam", 540, 2.7]],
				[["cam", 600, 1.6]],
				[["cam", 530, 2.8]],
				[["cam", 560, 1.9]],
				[["cam", 530, 3.0]],
				[["cam", 600, 1.6], ["face", "hush", -1]],
				[["at", "cinder", 60], ["go", "cinder", 400, 345], ["cam", 470, 2.2], [1.1, "pose", "cinder", "reach"], [1.2, "intro", "cinder"]],
				[["halt", "cinder"], ["cam", 470, 2.7, 6.0]],
				[["cam", 440, 2.9, 0.8]],
				[["cam", 470, 2.0]],
				# Down on the roof between them, and away without a look back.
				[["cam", 480, 2.4, 1.2], [0.3, "pose", "hush", "crouch"], [0.8, "put", 472], [0.8, "sound", "land"], [1.2, "pose", "hush", "idle"], ["still"], [1.6, "go", "hush", 1500, 190], [4.2, "go", "cinder", 456, 190], [4.6, "pose", "cinder", "crouch"], [5.0, "hold", "cinder"], [5.0, "sound", "pickup"], [5.4, "pose", "cinder", "idle"]]
			]
		}
	},
	"foundry": {
		"before": {
			"set": [["embers"], ["prop", "chimney", 300], ["prop", "door", 450], ["prop", "scrap", 900], ["prop", "ingots", 990], ["at", "cinder", 540, -1], ["hold", "cinder"], ["cam", 500, 2.4]],
			"cues": [
				[["cam", 520, 2.0, 0.8]],
				[["cam", 560, 1.7]],
				[["cam", 530, 2.6]],
				[["cam", 570, 1.7]],
				[["face", "cinder", 1], ["cam", 700, 1.3], ["shake", 5.0], ["sound", "drone_down"]],
				[["cam", 590, 2.6], [1.0, "go", "cinder", 600], [2.0, "put", 635], [2.0, "sound", "land"]]
			]
		},
		"after": {
			"set": [["embers"], ["prop", "ingots", 250], ["prop", "bellows", 380, 0, "belt"], ["at", "cinder", 530], ["put", 385, -64], ["boss", 820, "cracked"], ["cam", 800, 1.7]],
			"cues": [
				[["sparks", "boss", 30], [1.2, "pose", "boss", "down"], [1.2, "shake", 8.0], [1.2, "sound", "drone_down"], [1.4, "dark", 0.45], [2.9, "pose", "boss", "out"]],
				[["cam", 600, 1.6]],
				[["cam", 560, 2.0]],
				[["face", "cinder", -1], ["cam", 460, 2.2], ["drone", "thief", 320, -80, "lane_drone"], [0.5, "glide", "thief", 385, 416, 3.0], [2.0, "hold", "thief"], [2.4, "glide", "thief", -500, 140, 1.1], [2.4, "sound", "jump"]],
				[["cam", 520, 1.6]],
				[["cam", 530, 1.9]],
				[["cam", 530, 2.1], ["lose"], ["gone", "thief"]],
				[["flash"], ["shake", 4.0], ["sound", "phase"], ["cam", 530, 1.7], ["face", "cinder", 1]],
				[["cam", 545, 3.0]],
				[["cam", 560, 1.6], ["sixths", 4], ["sound", "drone_down"]]
			]
		}
	},
	"archive": {
		"before": {
			"set": [["platform", 780, "foundry", 620.0], ["prop", "signal", 480], ["at", "vesper", 610], ["cam", 700, 1.2]],
			"cues": [
				[["cam", 640, 1.8, 0.8]],
				[["cam", 660, 1.6, 0.8]],
				[["cam", 625, 2.8]],
				[["cam", 640, 2.0]],
				[["cam", 640, 1.5]],
				[["cam", 620, 2.8]],
				[["cam", 640, 1.9, 0.6]],
				[["cam", 700, 1.3], [2.5, "swap", "signal@480", "signal_go"], [2.5, "sound", "pickup"], [3.0, "go", "vesper", 755, 345], [3.45, "leap", "vesper", 1010, 90, 345], [4.3, "go", "vesper", 1600, 520]]
			]
		},
		"after": {
			"from": 12600.0, "then_in": "skybridge",
			"set": [["prop", "cabinet", 260], ["prop", "boxes", 340], ["prop", "lamp", 960], ["at", "vesper", 520], ["boss", 830, "jam"], ["hold", "vesper"], ["cam", 800, 1.6]],
			"cues": [
				[["sparks", "boss", 20], [1.3, "pose", "boss", "down"], [1.3, "shake", 8.0], [1.3, "sound", "drone_down"], [1.3, "sparks", "boss", 40]],
				[["cam", 530, 2.3], [0.6, "open"], [0.6, "sound", "pickup"]],
				[["cam", 560, 1.6]],
				[["cam", 560, 1.7]],
				[["cam", 530, 2.6]],
				[["cam", 560, 1.7]],
				[["cam", 545, 1.9, 0.8]],
				[["cam", 530, 2.6]],
				[["cam", 530, 2.0, 0.6]],
				[["cam", 530, 2.0]],
				[["cam", 530, 1.6, 0.6]],
				[["jumpcut", 640, 1.5], ["elsewhere", 3000.0], ["gone", "cabinet@260"], ["gone", "boxes@340"], ["gone", "lamp@960"], ["close"], ["gone", "boss"], ["at", "vesper", 540], ["prop", "skybridge/turret", 960], ["prop", "skybridge/crate", 880], ["at", "parity", 1200, -1], ["go", "parity", 720, 345], [0.5, "pose", "vesper", "crouch"]],
				[["pose", "vesper", "idle"], ["cam", 610, 2.4]],
				[["intro", "parity"], ["cam", 660, 2.8], [2.6, "face", "parity", 1]]
			]
		}
	},
	"skybridge": {
		"before": {
			# First they wait, on the edge of the bridge between two of its lamps. Hush sits apart.
			"line": 460.0,
			"set": [["prop", "turret", 240], ["prop", "frame", 980], ["prop", "door_lit", 345], ["prop", "door_lit", 815], ["at", "parity", 660, -1], ["at", "vesper", 570], ["at", "tether", 750, -1], ["at", "hush", 410, -1], ["at", "cinder", 500], ["pose", "hush", "sit"], ["hold", "vesper"], ["cam", 600, 1.1]],
			"cues": [
				[["cam", 590, 1.9, 0.8]],
				[["cam", 680, 2.3]],
				[["face", "cinder", -1], ["cam", 470, 2.7]],
				[["face", "hush", 1], ["cam", 460, 2.8], [1.5, "go", "cinder", 482, 120], [1.9, "pose", "cinder", "sit"]],
				[["cam", 590, 2.2], ["face", "cinder", 1], [0.4, "pose", "vesper", "crouch"], [0.8, "put", 540], [0.8, "prop", "blackout/cake", 614, 0, "cake"], [0.8, "sound", "pickup"], [1.3, "pose", "vesper", "sit"], [2.1, "pose", "parity", "sit"], [2.7, "pose", "tether", "sit"]],
				[["cam", 590, 1.9]],
				[["cam", 640, 2.7]],
				# Three knocks.
				[["cam", 580, 1.8], [1.0, "swap", "door_lit@345", "door"], [1.0, "swap", "door_lit@815", "door"], [1.15, "swap", "door_lit@345", "door_lit"], [1.15, "swap", "door_lit@815", "door_lit"], [1.5, "swap", "door_lit@345", "door"], [1.5, "swap", "door_lit@815", "door"], [1.65, "swap", "door_lit@345", "door_lit"], [1.65, "swap", "door_lit@815", "door_lit"], [2.0, "swap", "door_lit@345", "door"], [2.0, "swap", "door_lit@815", "door"], [2.15, "swap", "door_lit@345", "door_lit"], [2.15, "swap", "door_lit@815", "door_lit"]],
				[["cam", 650, 2.8]],
				[["cam", 500, 2.6]],
				[["cam", 580, 1.8]],
				[["cam", 440, 2.8]],
				[["cam", 595, 1.9]],
				# Everything stops. One slow move of the camera, from here to the end.
				[["freeze"], ["pose", "tether", "idle"], ["cam", 580, 2.6, 0.16]],
				[],
				[],
				[["quiet", 1.5]],
				[],
				# On their feet again, and the bridge goes on.
				[["thaw"], ["gone", "cake"], ["hold", "vesper"], ["pose", "vesper", "idle"], ["pose", "parity", "idle"], ["pose", "hush", "idle"], ["pose", "cinder", "idle"], ["cam", 650, 2.4, 1.0]],
				[["cam", 590, 2.6]],
				[["cam", 655, 3.0]],
				[["face", "parity", 1], ["cam", 760, 1.2]],
				[["cam", 700, 1.5], ["dark", 0.35]],
				[["dark", 0.0], ["cam", 760, 1.7], [1.4, "go", "parity", 1600, 230]]
			]
		},
		"after": {
			# The other three are at the edge all along, but only the last picture is wide enough.
			# The door behind WARDEN is the one they wake up next to.
			"set": [["prop", "turret", 190], ["prop", "door_lit", 235], ["prop", "door_lit", 705], ["prop", "blackout/doorway_shut", 940, 0, "shut"], ["at", "parity", 560], ["at", "vesper", 480], ["at", "hush", 46], ["at", "tether", 84], ["at", "cinder", 128], ["hold", "vesper"], ["boss", 850, "kneel"], ["cam", 830, 1.8]],
			"cues": [
				[["sparks", "boss", 30], ["cam", 800, 1.5, 0.7]],
				[["cam", 570, 2.6]],
				[["cam", 830, 2.0], ["sparks", "boss", 20]],
				[["cam", 500, 2.8]],
				[["cam", 560, 1.6], ["sixths", 6]],
				[["cam", 520, 2.0], ["sixths", 0]],
				[["cam", 520, 1.8]],
				[["cam", 490, 2.8]],
				[["cam", 620, 1.05, 1.6], ["dark", 0.3], ["loom"], ["shake", 12.0], ["sound", "drone_down"], [1.4, "shake", 12.0], [1.0, "face", "vesper", 1], ["still"],
					# The other three run to them, not away. It takes WARDEN first, then everybody at once.
					[1.5, "go", "cinder", 425, 345], [1.6, "go", "tether", 345, 345], [1.7, "go", "hush", 270, 345], [1.8, "go", "parity", 610, 230], [2.0, "sparks", "boss", 40], [2.0, "vanish", "boss"],
					[3.4, "flash"], [3.4, "sound", "phase"], [3.4, "shake", 9.0], [3.4, "taken"], [3.4, "slip", 550], [3.4, "collapse", "vesper"], [3.45, "collapse", "parity"], [3.5, "collapse", "cinder"], [3.55, "collapse", "tether"], [3.6, "collapse", "hush"]],
				# Their bodies stay here. Dispatch is the sixth, in the middle of a word.
				[["gone", "boss"], ["at", "hush", 270], ["pose", "hush", "lying"], ["at", "tether", 345], ["pose", "tether", "lying"], ["at", "cinder", 425], ["pose", "cinder", "lying"], ["at", "vesper", 480], ["pose", "vesper", "lying"], ["at", "parity", 610], ["pose", "parity", "lying"], ["put", 550], ["cam", 560, 1.3, 0.8], ["still"], [2.2, "cutoff"], [2.2, "sound", "phase"], [2.2, "shake", 6.0]]
			]
		}
	},
	"blackout": {
		"before": {
			"hide": "switch",
			"set": [["dark", 0.25], ["prop", "lamp", 250], ["prop", "lamp", 640], ["prop", "lamp", 1030], ["at", "vesper", 560], ["cam", 580, 2.6]],
			"cues": [
				[["fadein", "vesper"], ["cam", 580, 2.0, 0.6]],
				[["at", "hush", 480], ["fadein", "hush", 0.75], ["cam", 520, 2.3]],
				[["at", "cinder", 720, -1], ["fadein", "cinder"], ["cam", 640, 1.9]],
				[["at", "parity", 800, -1], ["fadein", "parity"], ["cam", 690, 1.8]],
				[["cam", 640, 1.6], ["swap", "lamp@640", "lamp_lit"], ["sound", "pickup"], ["dark", 0.0]],
				[["at", "tether", 400], ["fadein", "tether"], ["cam", 540, 2.0]],
				[["cam", 640, 1.6], [2.6, "go", "vesper", 640, 120], [2.6, "go", "hush", 632, 120], [2.6, "go", "tether", 626, 160], [2.6, "go", "cinder", 646, 90], [2.6, "go", "parity", 652, 120], [4.4, "flash"], [4.4, "sound", "phase"], [4.4, "gone", "hush"], [4.4, "gone", "tether"], [4.4, "gone", "cinder"], [4.4, "gone", "parity"], [4.4, "gone", "vesper"], [4.4, "at", "switch", 640]],
				[["intro", "switch"], ["cam", 760, 1.3], ["swap", "lamp@1030", "lamp_lit"], ["swap", "lamp@250", "lamp_lit"], [0.9, "go", "switch", 1600, 345]]
			]
		},
		"after": {
			# Awake on Skybridge, each of them where they fell.
			"then_in": "skybridge",
			"set": [["elsewhere", 0.0], ["prop", "skybridge/turret", 190], ["prop", "skybridge/door_lit", 235], ["prop", "skybridge/door_lit", 705, 0, "lamp"], ["prop", "doorway_shut", 940, 0, "shut"], ["at", "hush", 270], ["pose", "hush", "lying"], ["at", "tether", 345], ["pose", "tether", "lying"], ["at", "cinder", 425], ["pose", "cinder", "lying"], ["at", "vesper", 480], ["pose", "vesper", "lying"], ["at", "parity", 610], ["pose", "parity", "lying"], ["put", 550], ["cam", 480, 2.2]],
			"cues": [
				# The only answer is a door that stays shut.
				[["quiet", 2.4], [0.4, "wake", "vesper"], [1.5, "cam", 780, 1.7, 0.6]],
				[["cam", 400, 2.1], ["wake", "tether"], [0.6, "wake", "cinder"], [1.2, "wake", "hush"], [0.8, "face", "vesper", -1]],
				[["cam", 560, 2.2], ["wake", "parity"], [0.6, "face", "vesper", 1]],
				[["cam", 800, 1.7, 1.0], ["quiet", 0.8]],
				[["cam", 760, 1.8, 0.5], ["pass", "floor", "vesper"], [0.6, "go", "vesper", 660, 120]],
				[["cam", 610, 1.05, 1.0], ["screens"], ["sound", "pickup"], ["face", "vesper", -1], ["face", "parity", -1]],
				[["cam", 500, 1.1]],
				[["cam", 640, 1.0]],
				[["face", "vesper", 1], ["cam", 660, 1.5]],
				[["cam", 660, 2.9, 1.2]],
				# Back over the bridge, into the city. One of Parity's lamps goes out for a moment.
				[["cam", 590, 1.2, 1.0], [1.4, "go", "vesper", -400, 345], [4.6, "swap", "lamp", "skybridge/door"], [4.8, "swap", "lamp", "skybridge/door_lit"]]
			]
		},
		# After the title: the five of them on the edge of a roof, with a place left under the lamp.
		"roof": {
			"line": 440.0, "high": 170.0, "lamplight": true, "from": 5200.0,
			"set": [["prop", "lamp_lit", 640], ["prop", "cake", 657], ["at", "cinder", 470], ["at", "tether", 526], ["at", "vesper", 582], ["at", "hush", 718, -1], ["at", "parity", 776, -1], ["pose", "cinder", "sit"], ["pose", "tether", "sit"], ["pose", "vesper", "sit"], ["pose", "hush", "sit"], ["pose", "parity", "sit"], ["cam", 620, 1.15]],
			"cues": [
				[["cam", 610, 1.7, 0.5]],
				[["cam", 560, 2.3, 1.2]],
				[["cam", 610, 2.3, 1.2]],
				[["cam", 665, 2.0, 1.0]],
				[["cam", 520, 2.6, 1.2]],
				[["cam", 545, 2.6, 1.0]],
				[["cam", 680, 2.6, 1.0]],
				[["cam", 710, 2.6, 0.8]],
				[["cam", 610, 2.8, 0.8]],
				[["cam", 670, 2.4, 0.8]],
				[["cam", 610, 1.6, 1.2]],
				[["cam", 680, 2.2, 1.2]],
				[["cam", 645, 1.5, 0.9], [3.6, "swap", "lamp_lit@640", "lamp"], [3.75, "swap", "lamp_lit@640", "lamp_lit"], [4.2, "swap", "lamp_lit@640", "lamp"], [4.35, "swap", "lamp_lit@640", "lamp_lit"]],
				[["cam", 680, 1.6, 0.8]],
				[["cam", 560, 2.2, 1.0]],
				[["cam", 640, 1.0, 0.35]]
			]
		}
	}
}
