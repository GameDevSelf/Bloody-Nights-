class_name StoryRules
extends RefCounted
## The story, told in short dialogue scenes at the start of each stage and after each corridor.
## A line is [speaker, text]. Speakers: ARCHIVIST (the client, on the phone), YOU (the
## unnamed photographer), VOICE (something on the camcorder audio), THE OFFICIAL.

const ARCHIVIST := "ARCHIVIST"
const YOU := "YOU"
const VOICE := "VOICE"
const OFFICIAL := "THE OFFICIAL"


static func intro(stage: int) -> Array:
	match stage:
		1:
			return [
				[ARCHIVIST, "Listen to me very carefully. The iron perimeter gates were just chained from the outside. You are locked in."],
				[YOU, "What was that metallic groan? The clock tower bell just chimed on its own."],
				[ARCHIVIST, "It is 10:13 PM. Modern time just ceased. The palace has reshaped itself around you."],
				[VOICE, "...we are buried inside the cornerstone..."],
				[YOU, "There is freezing breath against my neck. Nobody is standing there."],
				[ARCHIVIST, "Raise the camcorder immediately. If it looks directly into your lens... do not scream. Run."],
			]
		2:
			return [
				[YOU, "A door just closed behind me. I did not touch it."],
				[ARCHIVIST, "That is the building letting you in. Keep photographing."],
			]
		3:
			return [
				[YOU, "These photographs were taken in 1961. The people in them are standing where I am standing."],
				[ARCHIVIST, "The plaque gives an order for viewing them. Follow it."],
			]
		4:
			return [
				[YOU, "The clock stopped at 10:13."],
				[ARCHIVIST, "That is the hour the night worker went missing. Nobody looked for him. Find out why."],
				[VOICE, "...he is still on the shift..."],
			]
		5:
			return [
				[YOU, "This tunnel is not on any plan."],
				[ARCHIVIST, "It is on one plan. The one they burned."],
				[VOICE, "...the cells were never empty..."],
			]
		6:
			return [
				[ARCHIVIST, "You are under the foundation. The original photograph was taken here. Recreate it."],
				[YOU, "And then?"],
				[ARCHIVIST, "Then the building has to decide what you are. Part of the record, or part of the wall."],
				[OFFICIAL, "You were not meant to find this room."],
			]
		_:
			return []


static func after_corridor(stage: int) -> Array:
	match stage:
		2:
			return [[YOU, "Something was in the armour. It was looking at me. It was looking at me the whole time."], [ARCHIVIST, "Keep the camcorder raised. It prefers you not to see it."]]
		4:
			return [[VOICE, "...you walked past me..."], [YOU, "The corridor is behind me. Why is it still moving?"]]
		5:
			return [[ARCHIVIST, "Almost there. You do not need to understand it. You only need to photograph it."]]
		_:
			return []


static func caught_line() -> Array:
	return [[VOICE, "...stay..."]]


static func has_intro(stage: int) -> bool:
	return not intro(stage).is_empty()
