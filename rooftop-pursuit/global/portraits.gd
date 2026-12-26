extends RefCounted
## Everyone who talks, in five moods. A row per mood, four 48x48 frames each,
## drawn by SPRITES-suggestions/global/source/moods.py. "switch" is static, "switch_seen" is not.

const SIZE := 48
const FRAMES := 4
const MOODS := ["calm", "angry", "sad", "surprised", "panicked"]
## Frames a second. Panic shakes, sadness hardly moves.
const SPEEDS := {"calm": 2.0, "angry": 6.0, "sad": 3.0, "surprised": 6.0, "panicked": 11.0}
const FOLDER := "res://global/assets/characters/contacts/"
const SHEETS := {
	"vesper": preload(FOLDER + "vesper.png"), "tether": preload(FOLDER + "tether.png"), "hush": preload(FOLDER + "hush.png"),
	"cinder": preload(FOLDER + "cinder.png"), "parity": preload(FOLDER + "parity.png"), "dispatch": preload(FOLDER + "dispatch.png"),
	"switch": preload(FOLDER + "switch.png"), "unknown": preload(FOLDER + "switch.png"), "switch_seen": preload(FOLDER + "switch_seen.png")
}
## The small mark alone, for over somebody's head.
const MARKS := preload(FOLDER + "marks.png")

static func area(who: String, mood: String, time: float) -> Rect2:
	var speed: float = SPEEDS[mood]
	if who in ["switch", "unknown"]: speed = maxf(speed, 7.0)
	return Rect2(posmod(int(time * speed), FRAMES) * SIZE, MOODS.find(mood) * SIZE, SIZE, SIZE)

static func picture(who: String, mood: String = "calm") -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = SHEETS[who]
	texture.region = area(who, mood, 0)
	return texture

## A Governor has no moods. This is the middle of its picture.
static func governor(boss: Dictionary) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = load(boss.sheet)
	var side: float = minf(boss.cell.x, boss.cell.y)
	texture.region = Rect2((boss.cell - Vector2(side, side)) / 2, Vector2(side, side))
	return texture
