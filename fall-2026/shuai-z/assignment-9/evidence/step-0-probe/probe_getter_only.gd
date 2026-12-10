extends RefCounted
## Helper for probe 2: a property with a getter and no setter, the shape the
## plan gives the scorpion's `state` (sessions/session-2-answer.md, 2.1).

var _state := 1

var state: int:
	get:
		return _state
