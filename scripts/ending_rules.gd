class_name EndingRules
extends RefCounted
## Which ending the player gets, and the ending text. See ideas/story-and-endings.md.

enum Ending { BREAK_THE_CYCLE, SEALED, OFFICIAL_RECORD }

## Battery after a retry of the foundation level: a fixed amount, not what the player had.
const RETRY_BATTERY := 60.0


## caught_in_finale wins over everything. Otherwise the evidence decides.
static func decide(caught_in_finale: bool, evidence_complete: bool) -> int:
	if caught_in_finale:
		return Ending.SEALED
	return Ending.BREAK_THE_CYCLE if evidence_complete else Ending.OFFICIAL_RECORD


static func text(id: int) -> Dictionary:
	match id:
		Ending.BREAK_THE_CYCLE:
			return {"title": "ENDING 1: BREAK THE CYCLE", "body": "The clock reaches 10:13 PM and the building returns to normal. The white plaster closes over the red brick.\n\nTwo entries now sit in the archive: a date each, and a blank line where a name should be. Recorded, still unnamed.\n\nYou walk out and look back. The clock runs.\n\nIn the old photographs the figures are gone. You are standing in one, behind the camera, with a shadow in the frame. Part of the record, not a victim of it."}
		Ending.SEALED:
			return {"title": "ENDING 2: SEALED", "body": "The building does not restart. It keeps you.\n\nThey take you down through the tunnel to the sealed place. The bricks close. The camcorder keeps recording until the timecode reaches 10:13 and the image cuts out.\n\nYears pass. A new photographer arrives at the courtyard at dusk. In the exhibition hall the crew photograph has one man too many. He is holding a camcorder. A faint REC dot sits in the corner of the frame.\n\nThe new photographer raises their camera. The frame glitches."}
		_:
			return {"title": "ENDING 3: THE OFFICIAL RECORD", "body": "You trigger the clock and the building goes quiet. The exit unlocks. You are paid and you file the clean photographs.\n\nThe archive publishes them as the official record.\n\nIn the credits the figures appear in the photographs one by one, slowly. The Official stands in the last one and looks at the camera.\n\nNothing is solved. You know it."}
