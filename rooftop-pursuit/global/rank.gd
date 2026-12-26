extends RefCounted
## How well a story district was run. Three things count: what was collected, how
## often the runner stumbled and how often they had to go back to a checkpoint.
## Time does not: the runner sets the pace, so it is nearly the same in every run.

const LETTERS := ["D", "C", "B", "A", "S", "P"]
const COLORS := [Color("7f9bb8"), Color("5fd38a"), Color("ffe066"), Color("ff9a3d"), Color("ff4f7d"), Color("ffd76a")]
const PERFECT := 5
## What S, A, B and C ask for. Anything worse is a D.
const FOUND := [1.0, 0.85, 0.55, 0.4]
const HITS := [0, 2, 5, 9]
const RETRIES := [0, 1, 2, 4]
## Points for S, A, B and C overall, out of 12. P takes all twelve.
const TOTALS := [10, 8, 5, 3]

## This attempt so far. It goes on over checkpoints and starts again with the district.
var hits := 0
var retries := 0
## The same at the last checkpoint of the district the story has reached: [hits, retries].
var kept := [0, 0]
## Best rank by district id. Starting the story over keeps it.
var best := {}
## The district just finished: found, total, hits, retries, grades, rank and the best before.
var result := {}

static func grade(value: float, limits: Array, more_is_better: bool = false) -> int:
	for at in limits.size():
		if (value >= limits[at]) if more_is_better else (value <= limits[at]): return 4 - at
	return 0

static func grades(found: int, total: int, hit: int, retried: int) -> Array:
	return [grade(found / float(maxi(1, total)), FOUND, true), grade(hit, HITS), grade(retried, RETRIES)]

static func overall(parts: Array) -> int:
	var points: int = parts[0] + parts[1] + parts[2]
	return PERFECT if points == 12 else grade(points, TOTALS, true)

func best_of(id: String) -> int: return best.get(id, -1)

func enter(continuing: bool) -> void:
	hits = kept[0] if continuing else 0
	retries = kept[1] if continuing else 0

## Going on from a checkpoint costs a retry. From the start it is a new attempt.
func begin(from_checkpoint: bool) -> void:
	if from_checkpoint: retries += 1
	else: enter(false)

func keep() -> void: kept = [hits, retries]
func forget() -> void: kept = [0, 0]

func finish(id: String, found: int, total: int) -> void:
	var parts := grades(found, total, hits, retries)
	result = {"found": found, "total": total, "hits": hits, "retries": retries, "grades": parts, "rank": overall(parts), "before": best_of(id)}
	best[id] = maxi(result.before, result.rank)

func restore(config: ConfigFile, ids: Array) -> void:
	best.clear()
	var saved: Variant = config.get_value("story", "ranks", {})
	if saved is Dictionary:
		for id in ids:
			if saved.get(id) is int and saved[id] >= 0: best[id] = mini(saved[id], PERFECT)
	var tally: Variant = config.get_value("story", "tally", [0, 0])
	forget()
	if tally is Array and tally.size() == 2 and tally[0] is int and tally[1] is int: kept = [maxi(0, tally[0]), maxi(0, tally[1])]

func save(config: ConfigFile) -> void:
	config.set_value("story", "ranks", best)
	config.set_value("story", "tally", kept)
