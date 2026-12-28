extends RefCounted

const CHANNELS := {
	"dispatch": {"name": "DISPATCH", "color": Color("72effe")},
	"switch": {"name": "SWITCH", "color": Color("ff8fc8")},
	"unknown": {"name": "???", "color": Color("b98fae")}
}
const PORTRAITS := preload("res://global/story/portraits.gd")
const RUNNERS := preload("res://global/player/runner_art.gd")
const CARD := Color("0e1728")
const BODY := Color("e4eeff")

var game: Node2D
var speaker := ""
var message := ""
var portrait: Texture2D
var contact_id := ""
var mood := "calm"
var accent := Color.WHITE
var remaining := 0.0
## Switch without the static, once the game says so. It breaks up over their first words.
var unmasked := false
var shown := 0.0
const CLEARS := 0.9

func _init(owner_game: Node2D) -> void: game = owner_game

func clear() -> void:
	speaker = ""
	message = ""
	portrait = null
	contact_id = ""
	unmasked = false
	remaining = 0.0

func receive(channel: String, words: String, feeling: String = "calm") -> void:
	unmasked = channel == "switch" and game.district() != null and game.district().unmasked()
	mood = feeling
	contact_id = ""
	if game.story.active and game.story.chapter().has("boss") and game.story.chapter().boss.id == channel:
		speaker = game.story.chapter().boss.name
		accent = game.story.chapter().boss.color
		portrait = PORTRAITS.governor(game.story.chapter().boss)
	else:
		contact_id = channel
		speaker = CHANNELS[channel].name if CHANNELS.has(channel) else RUNNERS.NAMES[channel]
		accent = CHANNELS[channel].color if CHANNELS.has(channel) else RUNNERS.COLORS[channel]
		portrait = PORTRAITS.picture(channel, mood)
	_show(words)

func _show(words: String) -> void:
	message = words
	shown = 0.0
	remaining = maxf(4.5, 1.8 + words.length() / 20.0)
	game.play_sound("click")

func advance(dt: float) -> void:
	remaining = maxf(0.0, remaining - dt)
	shown += dt

## The static tears away in bands, and there they are.
func _draw_switch(picture: Rect2) -> void:
	game.draw_texture_rect_region(PORTRAITS.SHEETS.switch_seen, picture, PORTRAITS.area("switch_seen", mood, shown if game.motion_enabled else 0.0))
	var tick := int(shown * 16)
	for band in 8:
		var gone: float = CLEARS * (0.35 + 0.65 * (posmod(band * 5, 8) / 7.0))
		if shown > gone or (shown > 0.3 and posmod(tick * 7 + band * 3, 4) == 0): continue
		game.draw_texture_rect_region(portrait.atlas, Rect2(picture.position + Vector2(0, band * 12), Vector2(96, 12)), Rect2(portrait.region.position + Vector2(0, band * 6), Vector2(48, 6)))

func draw() -> void:
	if game.state != "running" or remaining <= 0.0: return
	if not contact_id.is_empty(): portrait.region = PORTRAITS.area(contact_id, mood, shown if game.motion_enabled else 0.0)
	var card := Rect2(28, 166, 470, 104)
	if mood == "panicked" and game.motion_enabled and shown < 0.5: card.position += Vector2(posmod(int(shown * 40) * 5, 7) - 3, posmod(int(shown * 40) * 3, 5) - 2)
	game.draw_rect(card, CARD)
	game.draw_rect(card, accent.darkened(0.62), false, 1)
	game.draw_rect(Rect2(card.position, Vector2(3, card.size.y)), accent)
	# Twice the size it was drawn at.
	var picture := Rect2(card.position + Vector2(5, 4), Vector2(96, 96))
	if unmasked: _draw_switch(picture)
	else: game.draw_texture_rect(portrait, picture, false)
	game.text_at(speaker, card.position + Vector2(117, 31), 16, accent)
	var baseline := card.position.y + 57.0
	for line in message.split("\n"):
		game.text_at(line, Vector2(card.position.x + 117, baseline), 19, BODY)
		baseline += 21.0
