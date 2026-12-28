extends RefCounted
## The Breakline story: seven districts of one delivery, one file each in c1/districts/.
## In a district's CHAPTER, `before` and `after` play as scenes and `calls` are
## radio lines during the run, fired by position (`x`) or by boss armor broken
## (`done`). A scene line may end with a mood, and a call may have a `mood`: angry, sad,
## surprised or panicked (portraits.gd).
##
## Vesper, Tether and Dispatch are he, Cinder and Hush are she. Parity and Switch are
## constructs without a gender: they.
##
## How everyone talks:
##   Dispatch  tidy, whole sentences, like a form. Upset, he stops in the middle.
##   Vesper    fast and friendly, thinks out loud, never bothers with a last full stop.
##   Tether    clipped and gruff. Drops words, not full stops. A builder.
##   Hush      no capitals, no full stops, long pauses... until she is whole again.
##   Cinder    loud, warm, everything ends in an exclamation mark. Bad news makes her quiet.
##   Parity    perfect grammar, exact numbers, no contractions. Jokes with a straight face.
##   Switch    st-stutters through the static. In the last fight it is gone.
##   H.E.X.A   flawless, polite, always "we". Governors only shout forms.
##
## Radio lines are split by hand and must fit the radio card's two rows.

const DISTRICTS := ["lowline", "span", "signal_ward", "foundry", "archive", "skybridge", "blackout"]
static var LIST: Array[Dictionary] = _build()

static func _build() -> Array[Dictionary]:
	var chapters: Array[Dictionary] = []
	for id in DISTRICTS: chapters.append(load("res://c1/districts/%s.gd" % id).CHAPTER)
	return chapters

static func index_of(id: String) -> int:
	for index in LIST.size():
		if LIST[index].id == id: return index
	return -1
