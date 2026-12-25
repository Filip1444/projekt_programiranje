extends RefCounted

const CHANNELS := {
	"dispatch": {"name": "DISPATCH", "color": Color("72effe"), "portrait": preload("res://assets/vendor/warped-portraits/dispatch.png")},
	"switch": {"name": "SWITCH", "color": Color("ff8fc8"), "portrait": preload("res://assets/vendor/warped-portraits/switch.png")}
}
const CARD := Color("0e1728")
const BODY := Color("e4eeff")

var game: Node2D
var speaker := ""
var message := ""
var portrait: Texture2D
var accent := Color.WHITE
var remaining := 0.0
var debrief := false

func _init(owner_game: Node2D) -> void: game = owner_game

func clear() -> void:
	speaker = ""
	message = ""
	portrait = null
	remaining = 0.0
	debrief = false

func receive(channel: String, words: String, is_debrief: bool = false) -> void:
	var contact: Dictionary = CHANNELS[channel]
	speaker = contact.name
	portrait = contact.portrait
	accent = contact.color
	message = words
	remaining = maxf(4.5, 1.8 + words.length() / 20.0)
	debrief = is_debrief
	if not debrief: game.play_sound("click")

func advance(dt: float) -> void:
	if not debrief: remaining = maxf(0.0, remaining - dt)

func draw() -> void:
	if game.state != "running" or remaining <= 0.0 or debrief: return
	var card := Rect2(40, 170, 440, 88)
	game.draw_rect(card, CARD)
	game.draw_rect(card, accent.darkened(0.62), false, 1)
	game.draw_rect(Rect2(card.position, Vector2(3, card.size.y)), accent)
	game.draw_texture_rect(portrait, Rect2(52, 182, 64, 64), false)
	game.text_at(speaker, Vector2(133, 195), 16, accent)
	var baseline := 219.0
	for line in message.split("\n"):
		game.text_at(line, Vector2(133, baseline), 19, BODY)
		baseline += 21.0
