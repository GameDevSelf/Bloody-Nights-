class_name RankRules
extends RefCounted
## Run score and rank (S best, D worst). No nodes, so it is unit tested.
## Evidence matters most; being caught and wasted photos cost points; speed is a small bonus.

const PER_EVIDENCE := 100
const PER_GHOST := 50
const PER_HIT := 10
const PER_MISS := -2
const PER_CAUGHT := -75
const TIME_PAR := 900.0
const TIME_BONUS_MAX := 150
const ENDING_BONUS := {0: 300, 1: -100, 2: 0}
const THRESHOLDS := [["S", 1200], ["A", 900], ["B", 600], ["C", 300]]


static func new_stats() -> Dictionary:
	return {"hits": 0, "misses": 0, "caught": 0, "ghosts": 0, "seconds": 0.0}


static func time_bonus(seconds: float) -> int:
	return int(round(TIME_BONUS_MAX * clampf(1.0 - seconds / TIME_PAR, 0.0, 1.0)))


static func score(stats: Dictionary, evidence: int, ending: int) -> int:
	var s: int = evidence * PER_EVIDENCE
	s += int(stats.ghosts) * PER_GHOST + int(stats.hits) * PER_HIT + int(stats.misses) * PER_MISS
	s += int(stats.caught) * PER_CAUGHT
	s += time_bonus(float(stats.seconds))
	s += int(ENDING_BONUS.get(ending, 0))
	return maxi(s, 0)


static func rank(points: int) -> String:
	for t in THRESHOLDS:
		if points >= t[1]:
			return t[0]
	return "D"


static func clock(seconds: float) -> String:
	return "%02d:%02d" % [int(seconds) / 60, int(seconds) % 60]


static func summary(stats: Dictionary, evidence: int, total: int, ending: int, best: int) -> String:
	var pts := score(stats, evidence, ending)
	var shown_best := maxi(best, pts)
	return "RANK %s   SCORE %d   BEST %d%s\nTime %s   Photos %d / %d   Caught %d   Evidence %d / %d" % [
		rank(pts), pts, shown_best, "  (NEW BEST)" if pts > best else "",
		clock(float(stats.seconds)), int(stats.hits), int(stats.hits) + int(stats.misses),
		int(stats.caught), evidence, total]
