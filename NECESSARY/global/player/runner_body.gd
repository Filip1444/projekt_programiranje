extends RefCounted
## The runner's collision box, shared by movement and mission hazards.

const WIDTH := 26.0
const STANDING := 65.0
const SLIDING := 25.0
## Whatever a runner slides under stays this high above the roof: hoods and lamps are drawn up to 47 px tall.
const HEAD_ROOM := 48.0

static func rect(x: float, y: float, sliding: bool) -> Rect2:
	var height := SLIDING if sliding else STANDING
	return Rect2(x - WIDTH * 0.5, y - height, WIDTH, height)
