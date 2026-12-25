class_name MainScreen
extends MarginContainer
## The main screen: every fixed region, heading, label and button, under the
## names in hub/specs/main_screen.md. It only gives access to its nodes, and
## holds no rules. The texts of the value labels in the scene are stand-ins.

# Header
@onready var turn_label: Label = %TurnLabel
@onready var resources_label: Label = %ResourcesLabel
@onready var research_points_label: Label = %ResearchPointsLabel
@onready var upgrade_points_label: Label = %UpgradePointsLabel
@onready var threats_label: Label = %ThreatsLabel
@onready var archive_label: Label = %ArchiveLabel

# Meters
@onready var detection_bar: ProgressBar = %DetectionMeter/Bar
@onready var detection_value: Label = %DetectionMeter/ValueLabel
@onready var universe_bar: ProgressBar = %UniverseMeter/Bar
@onready var universe_value: Label = %UniverseMeter/ValueLabel
@onready var internal_bar: ProgressBar = %InternalMeter/Bar
@onready var internal_value: Label = %InternalMeter/ValueLabel

# Signal and log
@onready var signal_title: Label = %SignalTitle
@onready var readout: RichTextLabel = %Readout
@onready var log_text: RichTextLabel = %LogText

# Actions
@onready var action_buttons: Container = %ActionButtons
@onready var choice_buttons: Container = %ChoiceButtons
@onready var do_nothing: Button = %DoNothing
@onready var quantum_spy: Button = %QuantumSpy
@onready var stealth_probe: Button = %StealthProbe
@onready var relativistic_strike: Button = %RelativisticStrike
@onready var dimensional_collapse: Button = %DimensionalCollapse

# Internal security
@onready var scramblers: Button = %Scramblers
@onready var secret_police: Button = %SecretPolice
@onready var retrieval_team: Button = %RetrievalTeam
@onready var build_decoy: Button = %BuildDecoy
@onready var emergency_teleport: Button = %EmergencyTeleport
@onready var scrambler_status: Label = %ScramblerStatus
@onready var police_status: Label = %PoliceStatus
@onready var retrieval_status: Label = %RetrievalStatus
@onready var decoy_status: Label = %DecoyStatus

# Research
@onready var rp_label: Label = %RpLabel
@onready var current_label: Label = %CurrentLabel
@onready var queue_label: Label = %QueueLabel
@onready var weapons: Container = %Weapons
@onready var defensive: Container = %Defensive
@onready var special_projects: Container = %SpecialProjects

# Game over
@onready var game_over: Container = %GameOver
@onready var game_over_title: Label = %GameOverTitle
@onready var game_over_text: Label = %GameOverText
@onready var new_game_button: Button = %NewGameButton


## The detail label of one of the action or security buttons.
func detail_label(button: Button) -> Label:
	return get_node("%" + button.name + "Detail")


## The container for the upgrade buttons of one group, by the group's id.
## Buttons put in it get the smaller font of the upgrades from its theme.
func upgrade_container(group_id: StringName) -> Container:
	return get_node("%" + group_id)
