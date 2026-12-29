class_name MainScreen
extends MarginContainer
## The main screen: every fixed region, heading, label and button, under the
## names in hub/specs/main_screen.md. It only gives access to its nodes, and
## holds no rules. The labels that a redraw sets hold neutral stand-ins in the
## scene, which the first redraw of the connected screen replaces.

## Holds every region of a run, and the margin around them. The game-over overlay is beside it.
@onready var content: Container = %Content

# Header
@onready var turn_label: Label = %TurnLabel
@onready var resources_label: Label = %ResourcesLabel
@onready var threats_label: Label = %ThreatsLabel
@onready var archive_label: Label = %ArchiveLabel
@onready var map_button: Button = %MapButton
@onready var field_manual_button: Button = %FieldManualButton

# Meters
@onready var detection_bar: ProgressBar = %DetectionMeter/Bar
@onready var detection_value: Label = %DetectionMeter/ValueLabel
@onready var universe_bar: ProgressBar = %UniverseMeter/Bar
@onready var universe_value: Label = %UniverseMeter/ValueLabel
@onready var internal_bar: ProgressBar = %InternalMeter/Bar
@onready var internal_value: Label = %InternalMeter/ValueLabel

# Signal, log and known worlds
@onready var signal_title: Label = %SignalTitle
@onready var scope: ScopeView = %Scope
@onready var readout: RichTextLabel = %Readout
@onready var log_text: RichTextLabel = %LogText
@onready var known_worlds_text: RichTextLabel = %KnownWorldsText

# Frequency analyzer
@onready var open_analyzer: Button = %OpenAnalyzer
@onready var analyzer_panel: Container = %AnalyzerPanel
@onready var attempts_label: Label = %AttemptsLabel
@onready var spectrum: SpectrumView = %Spectrum
@onready var close_analyzer: Button = %CloseAnalyzer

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
@onready var decoy_row: Container = %DecoyRow
@onready var decoy_status: Label = %DecoyStatus

# Research
@onready var current_label: Label = %CurrentLabel
@onready var queue_label: Label = %QueueLabel
@onready var weapons: Container = %Weapons
@onready var defensive: Container = %Defensive
@onready var special_projects: Container = %SpecialProjects

# The report of the last turn
@onready var turn_report: TurnReport = %TurnReport

# Game over
@onready var game_over: Container = %GameOver
@onready var game_over_title: Label = %GameOverTitle
@onready var game_over_text: Label = %GameOverText
@onready var summary_turn: Label = %SummaryTurn
@onready var summary_detection: Label = %SummaryDetection
@onready var summary_internal: Label = %SummaryInternal
@onready var summary_resources: Label = %SummaryResources
@onready var new_game_button: Button = %NewGameButton
@onready var main_menu_button: Button = %MainMenuButton


## Here and not in _ready, so that the look is there before the screen enters the tree.
func _init() -> void:
	theme = ConsoleTheme.shared()


## The detail label of one of the action or security buttons.
func detail_label(button: Button) -> Label:
	return get_node("%" + button.name + "Detail")


## The button of one of the analyzer's answers, by the answer's id.
func answer_button(id: StringName) -> Button:
	return get_node("%" + id)


## The container for the upgrade buttons of one group, by the group's id.
## Buttons put in it get the smaller font of the upgrades from its theme.
func upgrade_container(group_id: StringName) -> Container:
	return get_node("%" + group_id)
