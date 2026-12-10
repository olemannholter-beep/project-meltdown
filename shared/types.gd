class_name Sector84Types
extends RefCounted

enum PowerRail {
	COOLING,
	DEFENSE,
	FACILITY,
}

enum StationFocus {
	OVERVIEW,
	REACTOR,
	TERMINAL,
	INSPECTOR,
}

enum StampVerdict {
	PENDING,
	APPROVED,
	SHREDDED,
}

enum AlertLevel {
	NOMINAL,
	ELEVATED,
	REDLINE,
	MELTDOWN,
}

enum FuseState {
	INTACT = 0,
	BLOWN = 1,
	EMPTY = 2,
}

const FUSE_CIRCUITS: Array[String] = ["ptn1", "ptn2", "k500", "tgsn", "rzm_crane"]

const SAFE_MW_LIMIT: float = 100.0
const MAX_REDLINE_MW: float = 180.0
const MIN_RAIL_MW: float = 0.0
const MAX_RAIL_MW: float = 100.0

const AMBIENT_TEMP_C: float = 280.0
const NOMINAL_TEMP_C: float = 340.0
const REDLINE_TEMP_C: float = 750.0
const MELTDOWN_TEMP_C: float = 1200.0

const COLOR_BAKELITE_BLACK: Color = Color("#141414")
const COLOR_SOVIET_GREEN: Color = Color("#23332b")
const COLOR_CRT_PHOSPHOR: Color = Color("#33ff66")
const COLOR_HAZARD_YELLOW: Color = Color("#ffb000")
const COLOR_ALARM_RED: Color = Color("#ff2a2a")
const COLOR_TRACTOR_PAPER: Color = Color("#e6dec3")


class DirectiveData extends RefCounted:
	var id: String = ""
	var title: String = ""
	var ministry_header: String = ""
	var auth_code: String = ""
	var is_cia_forgery: bool = false
	var forgery_flaw: String = ""
	var verdict: StampVerdict = StampVerdict.PENDING

	func _init(
		p_id: String = "",
		p_title: String = "",
		p_ministry_header: String = "",
		p_auth_code: String = "",
		p_is_cia_forgery: bool = false,
		p_forgery_flaw: String = "",
		p_verdict: StampVerdict = StampVerdict.PENDING
	) -> void:
		id = p_id
		title = p_title
		ministry_header = p_ministry_header
		auth_code = p_auth_code
		is_cia_forgery = p_is_cia_forgery
		forgery_flaw = p_forgery_flaw
		verdict = p_verdict
