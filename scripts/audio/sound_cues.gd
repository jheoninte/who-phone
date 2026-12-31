class_name SoundCues
extends RefCounted

const DIRECTIONS := ["outside", "door", "room", "cabin", "system"]
const DISTANCES := ["near", "mid", "far"]
const PATTERNS := {
	"hap_tap_soft": [[16, 0, 0.28]],
	"hap_double_tick": [[10, 45, 0.60], [10, 0, 0.50]],
	"hap_threat_knock": [[45, 110, 0.82], [55, 0, 0.95]],
	"hap_alarm_flutter": [[18, 37, 0.62], [18, 37, 0.70], [18, 0, 0.74]],
}
# Category, direction, distance, hold and fade in milliseconds, optional haptic.
const CUES := {
	"gate": ["impact", "outside", "far", 2800, 850],
	"steps_up": ["movement", "door", "mid", 3000, 550],
	"steps_down": ["movement", "outside", "far", 2800, 950],
	"steps_slow": ["movement", "door", "near", 3200, 540, "hap_threat_knock"],
	"steps_back": ["movement", "outside", "far", 3100, 850],
	"steps_run": ["movement", "outside", "mid", 2900, 580],
	"steps_rush": ["movement", "door", "near", 2900, 580],
	"lid": ["device", "door", "near", 2800, 520, "hap_double_tick"],
	"keypad": ["device", "door", "near", 3350, 620, "hap_double_tick"],
	"key": ["device", "system", "near", 2500, 420, "hap_double_tick"],
	"switch": ["device", "room", "near", 2600, 480, "hap_double_tick"],
	"shutter_up": ["impact", "outside", "mid", 3250, 740, "hap_threat_knock"],
	"tap": ["impact", "outside", "near", 3400, 550, "hap_threat_knock"],
	"knock": ["impact", "door", "near", 3400, 550, "hap_threat_knock"],
	"room_knock": ["speech", "door", "near", 3400, 530, "hap_threat_knock"],
	"room_elevator": ["movement", "outside", "mid", 3400, 720],
	"room_bell": ["speech", "door", "near", 3300, 640],
	"dorm_knock": ["impact", "door", "near", 3200, 640, "hap_threat_knock"],
	"door": ["impact", "door", "near", 3000, 600, "hap_double_tick"],
	"car_door": ["impact", "cabin", "near", 2900, 500, "hap_threat_knock"],
	"taxi_horn": ["warning", "outside", "mid", 2900, 760, "hap_alarm_flutter"],
	"taxi_engine_off": ["ambience", "cabin", "near", 3800, 820],
	"taxi_engine_start": ["device", "cabin", "near", 3200, 690, "hap_double_tick"],
	"train": ["warning", "outside", "far", 3450, 1050, "hap_alarm_flutter"],
	"siren": ["warning", "outside", "far", 3550, 1050, "hap_alarm_flutter"],
	"buzz": ["warning", "system", "near", 2800, 500, "hap_alarm_flutter"],
}


static func get_cue(id: String) -> Dictionary:
	var values: Array = CUES.get(id, ["impact", "room", "mid", 3400, 500])
	return {
		"cue_id": id, "sound_id": "switch" if id == "taxi_engine_off" else id,
		"category": values[0], "source_direction": values[1],
		"distance": values[2], "hold_ms": values[3], "fade_ms": values[4],
		"haptic": values[5] if values.size() > 5 else "",
	}
