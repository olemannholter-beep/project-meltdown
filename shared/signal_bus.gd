extends Node

signal power_distribution_changed(
	cooling_mw: float,
	defense_mw: float,
	facility_mw: float,
	total_mw: float,
	is_redline: bool
)
signal shift_clutch_changed(engaged: bool)
signal core_temp_changed(core_temp: float, alert_level: Sector84Types.AlertLevel)
signal az5_triggered()
signal station_focus_changed(station: Sector84Types.StationFocus)
signal komrad_message_emitted(channel: String, message: String, severity: int)
signal directive_printed(directive: Sector84Types.DirectiveData)
signal directive_stamped(
	directive_id: String,
	verdict: Sector84Types.StampVerdict,
	was_correct: bool
)
signal facility_flicker_changed(intensity: float)
signal qa_smoke_mode_changed(enabled: bool)
