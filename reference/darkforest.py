import random
import sys
import logging
from enum import Enum
from functools import partial
from PyQt6.QtWidgets import (
    QApplication, QMainWindow, QWidget, QVBoxLayout, QHBoxLayout, QGridLayout,
    QLabel, QPushButton, QGroupBox, QTextEdit, QProgressBar, QSlider,
    QSizePolicy, QStackedWidget, QFrame,
)
from PyQt6.QtCore import Qt, QTimer
from PyQt6.QtGui import QFont, QColor, QPalette

from scope_widget import SignalScopeWidget
from audio_manager import GameAudio
from decipher_minigame import DecipherPanel

# Set up logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('dark_forest_debug.log', mode='w'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# ======================
# Game Configuration
# ======================
class GameConstants:
    INITIAL_RESOURCES = 850.0
    RESOURCES_PER_TURN = 7.0
    INITIAL_THREATS = 10
    MAX_DETECTION_LEVEL = 100
    RESEARCH_COMPLETION_TURNS = 3
    RESEARCH_POINTS_PER_TURN = 0.5
    UPGRADE_POINTS_PER_TURN = 8.0
    RELATIVISTIC_CIV_RESOURCE_BONUS = (28, 50)
    RELATIVISTIC_CIV_UP_BONUS = (6, 11)
    DIMENSIONAL_CIV_RESOURCE_BONUS = (45, 75)
    DIMENSIONAL_CIV_UP_BONUS = (12, 20)
    TOOLTIP_DURATION_MS = 12000
    DESPERATION_COLLAPSE_BONUS = 35
    FAILURE_WAIT_DETECTION_BONUS = 12
    DECIPHER_ATTEMPTS_PER_SIGNAL = 2
    DECIPHER_FAIL_DETECTION = 10
    DECIPHER_SUCCESS_RP = 1.5
    INITIAL_INTERNAL_STABILITY = 80
    HUNTER_SPAWN_THRESHOLD = 55
    HUNTER_SPAWN_CHANCE = 0.2
    HUNTER_DURATION_TURNS = 10
    SPECIAL_EVENT_CHANCE = 0.12
    TOMB_WORLD_CHANCE = 0.02
    ASSESSMENT_ERROR_CHANCE = 0.18
    SPARE_CIV_THREAT_CHANCE = 0.45
    INACTION_THREAT_CHANCE = 0.35
    WINDOW_WIDTH = 1920
    WINDOW_HEIGHT = 1080
    MIN_WINDOW_WIDTH = 1280
    MIN_WINDOW_HEIGHT = 720

# ======================
# Enums and Data Classes
# ======================
class TechCategory(Enum):
    WEAPONS = "Weapons"
    DEFENSIVE = "Defensive"
    SPECIAL = "Special Projects"

class EventType(Enum):
    GHOST_SIGNAL = "Ghost Signal"
    SPY_PROBE = "Spy Probe"
    TOMB_WORLD = "Tomb World"

class SignalPhase(Enum):
    BLUE_SHIFT = "Blue shift (moving toward us)"
    RED_SHIFT = "Red shift (moving away)"
    NEUTRAL = "No significant shift"
    ANOMALOUS = "Anomalous" # For events

class SignalSource(Enum):
    HABITABLE_PLANET = "Habitable planet"
    GAS_GIANT = "Gas giant"
    NEUTRON_STAR = "Neutron star"
    ROGUE_PLANET = "Rogue planet"
    BINARY_SYSTEM = "Binary star system"
    EMPTY_SPACE = "Empty Space" # For events
    NEAR_SYSTEM = "Near-System Object" # For events
    SUBSPACE_ANOMALY = "Subspace Anomaly" # For events


class SignalType(Enum):
    NATURAL = "Natural phenomena"
    SIMPLE = "Simple repeating pattern"
    COMPLEX = "Complex modulation"
    MATHEMATICAL = "Mathematical sequences"
    BROADCAST = "Directed broadcast"
    REPEATING_ECHO = "Repeating Echo" # For events

class WeaponType(Enum):
    QUANTUM_SPY = "Quantum spy device"
    STEALTH_PROBE = "Stealth probe"
    RELATIVISTIC_STRIKE = "Relativistic strike"
    DIMENSIONAL_COLLAPSE = "Dimensional collapse"
    NONE = "No action"

class CivTrait(Enum):
    TECHNOLOGICALLY_ADVANCED = "Technologically Advanced"
    HIVE_MIND = "Hive Mind"
    NATURALLY_STEALTHY = "Naturally Stealthy"
    AGGRESSIVE = "Aggressive"
    FRAGILE = "Fragile"


_CIV_PHASES = [SignalPhase.BLUE_SHIFT, SignalPhase.RED_SHIFT, SignalPhase.NEUTRAL]
_CIV_SOURCES = [
    SignalSource.HABITABLE_PLANET, SignalSource.GAS_GIANT, SignalSource.NEUTRON_STAR,
    SignalSource.ROGUE_PLANET, SignalSource.BINARY_SYSTEM,
]
_CIV_SIGNAL_TYPES = [
    SignalType.NATURAL, SignalType.SIMPLE, SignalType.COMPLEX,
    SignalType.MATHEMATICAL, SignalType.BROADCAST,
]
_SOURCE_WEIGHTS = [4, 1, 1, 1, 1]


def signal_fingerprint(civ):
    """Unique signature for cataloguing repeat detections."""
    return (civ.phase, civ.source, civ.signal_type)


def assess_technosignature(civ):
    """Player-facing technosignature estimate; may disagree with ground truth."""
    if getattr(civ, "is_hunter", False):
        return "anomalous — priority track"
    if getattr(civ, "is_event", False):
        return "non-standard — manual review advised"

    if civ.is_civilization:
        bucket = random.choices(
            ["elevated", "moderate", "elevated"],
            weights=[0.45, 0.35, 0.2],
            k=1,
        )[0]
    else:
        bucket = random.choices(
            ["low", "low", "moderate", "low"],
            weights=[0.5, 0.25, 0.15, 0.1],
            k=1,
        )[0]

    if random.random() < GameConstants.ASSESSMENT_ERROR_CHANCE:
        if bucket == "low":
            bucket = "moderate"
        elif bucket == "elevated":
            bucket = "low"
        else:
            bucket = random.choice(["low", "elevated"])

    return bucket


class Technology:
    UPGRADE_TREES = {
        TechCategory.WEAPONS: {
            WeaponType.QUANTUM_SPY: {
                "Logistics": {
                    "research_cost": 6, "upgrade_cost": 95, "prerequisite": "Basic",
                    "cost_reduction": 0.18,
                    "tooltip": "Streamlines entangled particle deployment. Reduces Quantum Spy resource cost by 18%.",
                },
                "Advanced": {
                    "research_cost": 10, "upgrade_cost": 150, "prerequisite": "Basic",
                    "effectiveness_bonus": 10, "detection_multiplier": 0.9,
                    "tooltip": "Enhanced quantum arrays: +10% effectiveness, −10% detection on use, sharper intel.",
                },
                "Singularity": {
                    "research_cost": 25, "upgrade_cost": 400, "prerequisite": "Advanced",
                    "effectiveness_bonus": 20, "detection_multiplier": 0.8,
                    "tooltip": "Singularity emitters: +20% effectiveness (stacks), −20% detection, elite suppression.",
                },
            },
            WeaponType.STEALTH_PROBE: {
                "Logistics": {
                    "research_cost": 5, "upgrade_cost": 85, "prerequisite": "Basic",
                    "cost_reduction": 0.18,
                    "tooltip": "Pre-positioned probe caches. Reduces Stealth Probe resource cost by 18%.",
                },
                "Cloaked": {
                    "research_cost": 8, "upgrade_cost": 100, "prerequisite": "Basic",
                    "effectiveness_bonus": 8, "detection_multiplier": 0.75,
                    "tooltip": "Masked probes: +8% effectiveness, −25% detection, improved survey intel.",
                },
                "Phantom": {
                    "research_cost": 20, "upgrade_cost": 300, "prerequisite": "Cloaked",
                    "effectiveness_bonus": 15, "detection_multiplier": 0.5,
                    "tooltip": "Phantom profile: +15% effectiveness (stacks), −50% detection, deep recon intel.",
                },
            },
            WeaponType.RELATIVISTIC_STRIKE: {
                "Logistics": {
                    "research_cost": 4, "upgrade_cost": 70, "prerequisite": "Basic",
                    "cost_reduction": 0.18,
                    "tooltip": "Mass-driver prefetch lanes. Reduces Relativistic Strike resource cost by 18%.",
                },
                "Precision": {
                    "research_cost": 5, "upgrade_cost": 80, "prerequisite": "Basic",
                    "effectiveness_bonus": 12, "detection_multiplier": 0.85,
                    "tooltip": "Precision fire control: +12% strike effectiveness, −15% detection spike.",
                },
                "Silent": {
                    "research_cost": 15, "upgrade_cost": 200, "prerequisite": "Precision",
                    "effectiveness_bonus": 5, "detection_multiplier": 0.6,
                    "tooltip": "Silent launch: +5% effectiveness (stacks), −40% detection on strikes.",
                },
            },
            WeaponType.DIMENSIONAL_COLLAPSE: {
                "Logistics": {
                    "research_cost": 8, "upgrade_cost": 120, "prerequisite": "Basic",
                    "cost_reduction": 0.18,
                    "tooltip": "Stabilized void projectors with reclaimed exotic matter. Reduces Dimensional Collapse cost by 18%.",
                },
                "Void": {
                    "research_cost": 15, "upgrade_cost": 200, "prerequisite": "Basic",
                    "effectiveness_bonus": 12, "stability_multiplier": 0.85,
                    "tooltip": "Void tuning: +12% effectiveness, −15% universe stability damage.",
                },
                "Oblivion": {
                    "research_cost": 30, "upgrade_cost": 500, "prerequisite": "Void",
                    "effectiveness_bonus": 18, "stability_multiplier": 0.7,
                    "tooltip": "Oblivion yield: +18% effectiveness (stacks), −30% stability damage.",
                },
            },
        },
        TechCategory.DEFENSIVE: {
            "Core Systems": {
                "Improved Cloaking": {
                    "research_cost": 12, "upgrade_cost": 200, "prerequisite": "Basic",
                    "tooltip": "Reduces detection gained from offensive actions by 10%.",
                },
                "Advanced Decoys": {
                    "research_cost": 18, "upgrade_cost": 250, "prerequisite": "Improved Cloaking",
                    "tooltip": "Unlocks construction of high-energy decoys that can absorb Hunter strikes.",
                },
                "Emergency Teleport": {
                    "research_cost": 35, "upgrade_cost": 600, "prerequisite": "Advanced Decoys",
                    "tooltip": "One-time emergency displacement — breaks Hunter lock at a loyalty cost.",
                },
            }
        },
        TechCategory.SPECIAL: {
            "Unique Signals": {
                "Decode Ghost Signal": {
                    "research_cost": 1, "upgrade_cost": 50, "prerequisite": "Basic", "hidden": True,
                    "tooltip": "Decode the repeating echo from the destroyed system.",
                },
            }
        },
    }

    WEAPON_DESCRIPTIONS = {
        WeaponType.NONE: (
            "Log the signature to the archive and advance without firing.\n"
            "Uncatalogued technosignatures may escalate if left alone."
        ),
        WeaponType.QUANTUM_SPY: (
            "Deploy entangled particles for intelligence and tech suppression.\n"
            "Ineffective against hive-mind targets."
        ),
        WeaponType.STEALTH_PROBE: (
            "Immediate reconnaissance. Raises detection risk but reveals more detail over time."
        ),
        WeaponType.RELATIVISTIC_STRIKE: (
            "Cost-efficient kill vehicle. Successful strikes on confirmed civilizations "
            "yield bonus resources and upgrade points."
        ),
        WeaponType.DIMENSIONAL_COLLAPSE: (
            "Ultimate erasure — high cost and universe stability damage.\n"
            "Successful strikes on confirmed civilizations yield large resource and UP bonuses."
        ),
    }

    def __init__(self):
        self.purchased_upgrades = {
            key: {"Basic"} for cat in self.UPGRADE_TREES.values() for key in cat
        }
        self.universe_stability = 100

    def apply_upgrade(self, category, key, upgrade_name):
        if upgrade_name in self.purchased_upgrades[key]:
            return False
        self.purchased_upgrades[key].add(upgrade_name)
        return True

    def weapon_cost_reduction(self, weapon_key) -> float:
        total = 0.0
        tree = self.UPGRADE_TREES[TechCategory.WEAPONS].get(weapon_key, {})
        purchased = self.purchased_upgrades.get(weapon_key, set())
        for name, data in tree.items():
            if name in purchased:
                total += data.get("cost_reduction", 0.0)
        return min(0.55, total)

    @staticmethod
    def upgrade_tooltip(category, key, upgrade_name, data) -> str:
        if data.get("tooltip"):
            lines = [data["tooltip"]]
        else:
            lines = [upgrade_name]
        lines.append(f"Research: {data['research_cost']} RP · Purchase: {data['upgrade_cost']} UP")
        lines.append(f"Requires: {data['prerequisite']}")
        if data.get("cost_reduction"):
            lines.append(f"Cost reduction: {int(data['cost_reduction'] * 100)}%")
        if data.get("effectiveness_bonus"):
            lines.append(f"Effectiveness: +{data['effectiveness_bonus']}% (when installed)")
        if data.get("detection_multiplier"):
            lines.append(f"Detection on use: ×{data['detection_multiplier']:.2f}")
        if data.get("stability_multiplier"):
            lines.append(f"Stability damage: ×{data['stability_multiplier']:.2f}")
        return "\n".join(lines)

    def weapon_effectiveness_bonus(self, weapon_key) -> int:
        tree = self.UPGRADE_TREES[TechCategory.WEAPONS].get(weapon_key, {})
        purchased = self.purchased_upgrades.get(weapon_key, set())
        total = 0
        for name, data in tree.items():
            if name in purchased:
                total += data.get("effectiveness_bonus", 0)
        return total

    def weapon_detection_multiplier(self, weapon_type) -> float:
        tree = self.UPGRADE_TREES[TechCategory.WEAPONS].get(weapon_type, {})
        purchased = self.purchased_upgrades.get(weapon_type, set())
        mult = 1.0
        for name, data in tree.items():
            if name in purchased and "detection_multiplier" in data:
                mult *= data["detection_multiplier"]
        return mult

    def dimensional_stability_multiplier(self) -> float:
        weapon = WeaponType.DIMENSIONAL_COLLAPSE
        tree = self.UPGRADE_TREES[TechCategory.WEAPONS][weapon]
        purchased = self.purchased_upgrades.get(weapon, set())
        mult = 1.0
        for name, data in tree.items():
            if name in purchased and "stability_multiplier" in data:
                mult *= data["stability_multiplier"]
        return mult

class SpecialEvent:
    def __init__(self, event_type):
        self.event_type = event_type
        self.stage = 0
        self.is_event = True
        self.is_threat = False
        self.is_civilization = False
        self.is_powerful = True
        self.traits = set()
        
        if self.event_type == EventType.GHOST_SIGNAL:
            self.phase = SignalPhase.ANOMALOUS
            self.source = SignalSource.EMPTY_SPACE
            self.signal_type = SignalType.REPEATING_ECHO
            self.distance = random.randint(80, 150)
        elif self.event_type == EventType.SPY_PROBE:
            self.phase = SignalPhase.NEUTRAL
            self.source = SignalSource.NEAR_SYSTEM
            self.signal_type = SignalType.SIMPLE
            self.distance = random.randint(1, 5)
        elif self.event_type == EventType.TOMB_WORLD:
            self.phase = SignalPhase.ANOMALOUS
            self.source = SignalSource.SUBSPACE_ANOMALY
            self.signal_type = SignalType.NATURAL
            self.distance = 0

    def get_signal_description(self, catalogued=False, tech_estimate="unknown"):
        if self.event_type == EventType.GHOST_SIGNAL:
            if self.stage == 0:
                return "<b>Signal Source:</b> Empty Space<br><b>Signal Type:</b> Complex, repeating echo<br><br>A highly complex signal is emanating from a sector of space believed to be devoid of star systems. It repeats on a long, slow cycle. It could be a natural phenomenon, or something far stranger."
            elif self.stage == 1:
                return "<b>Signal Source:</b> Destroyed System<br><b>Signal Type:</b> Decaying Echo<br><br>Your probe reveals the source: the shattered remnants of a star system. The signal is a ghost, an automated plea echoing from a dead world. The debris field is rich with resources. The signal itself contains vast amounts of data, which could be researched."
        elif self.event_type == EventType.SPY_PROBE:
            return "<b>Signal Source:</b> Near-System Object<br><b>Signal Type:</b> Faint, repeating pattern<br><br>A faint signal has been detected dangerously close to our system. It matches the profile of a stealth reconnaissance probe. We don't know its origin or purpose. It may be one of ours, or it may be hostile."
        elif self.event_type == EventType.TOMB_WORLD:
            return "<b>Signal Source:</b> Subspace Anomaly<br><b>Signal Type:</b> Gravitational Distortion<br><br>A rare subspace fold has been detected. Inside is a 'tomb world' - a planet encased in a protective shell, preserving the last remnants of a dead civilization. Interacting with it is extremely risky."
        return "Anomalous Signal Detected."

    def get_weapon_cost(self, weapon_type):
        """Events cannot be targeted by standard weapons, so return an impossible cost."""
        return (99999, 0)

class Civilization:
    def __init__(self, is_hunter=False):
        self.is_hunter = is_hunter
        self.is_event = False
        self.threat_level = random.randint(1, 100)
        self.phase = random.choice(_CIV_PHASES)
        self.source = random.choices(_CIV_SOURCES, weights=_SOURCE_WEIGHTS, k=1)[0]
        self.signal_type = random.choice(_CIV_SIGNAL_TYPES)
        self.distance = random.randint(1, 100)
        self.traits = self._assign_traits()
        self.is_civilization = self._determine_if_civilization()
        self.is_threat = self._determine_if_threat()
        self.is_powerful = random.random() < 0.1 or self.is_hunter
        
        if self.is_hunter:
            self.is_threat = True
            self.threat_level = random.randint(70, 100)
            self.traits.add(CivTrait.AGGRESSIVE)
            self.traits.add(CivTrait.TECHNOLOGICALLY_ADVANCED)

        self.threat_level = min(100, max(1, self.threat_level))
    
    def _assign_traits(self):
        traits = set()
        num_traits = random.choices([0, 1, 2], weights=[0.6, 0.3, 0.1], k=1)[0]
        if num_traits > 0:
            available_traits = list(CivTrait)
            for _ in range(num_traits):
                trait = random.choice(available_traits)
                traits.add(trait)
                available_traits.remove(trait)
        return traits

    def _determine_if_civilization(self):
        if self.source == SignalSource.HABITABLE_PLANET:
            if self.signal_type in [SignalType.COMPLEX, SignalType.MATHEMATICAL, SignalType.BROADCAST]:
                return True
        return False

    def _determine_if_threat(self):
        if not self.is_civilization: return False
        if CivTrait.AGGRESSIVE in self.traits: return True
        
        threat_score = 0
        if self.phase == SignalPhase.BLUE_SHIFT: threat_score += 30
        if self.source == SignalSource.HABITABLE_PLANET: threat_score += 40
        if self.signal_type == SignalType.BROADCAST: threat_score += 30
        threat_score += (100 - self.distance) / 2
        
        if CivTrait.NATURALLY_STEALTHY in self.traits:
            threat_score *= 0.7
            
        return threat_score > 60

    def get_weapon_cost(self, weapon_type):
        if weapon_type == WeaponType.NONE: return 0, 0
        
        base_cost = {
            WeaponType.QUANTUM_SPY: 102, WeaponType.STEALTH_PROBE: 60,
            WeaponType.RELATIVISTIC_STRIKE: 40, WeaponType.DIMENSIONAL_COLLAPSE: 200
        }[weapon_type]
        
        modifier = 1.0 + (self.distance / 50.0)
        
        effectiveness = {
            WeaponType.QUANTUM_SPY: 80, WeaponType.STEALTH_PROBE: 60,
            WeaponType.RELATIVISTIC_STRIKE: 90, WeaponType.DIMENSIONAL_COLLAPSE: 100
        }[weapon_type]

        if self.is_powerful: effectiveness -= 30
        if CivTrait.TECHNOLOGICALLY_ADVANCED in self.traits: effectiveness -= 20
        if CivTrait.FRAGILE in self.traits: effectiveness += 25
        if CivTrait.HIVE_MIND in self.traits and weapon_type == WeaponType.QUANTUM_SPY:
            effectiveness = 0

        return (base_cost * modifier), max(0, min(100, effectiveness))

    def get_signal_description(self, catalogued=False, tech_estimate="unknown"):
        desc = []
        if self.is_hunter:
            desc.append("<font color='#FF4444'><b>TRACK CLASS: HOSTILE INTERCEPT — respond immediately</b></font>")

        phase_hint = {
            SignalPhase.BLUE_SHIFT: "spectral energy biased toward the observer (closing geometry suspected)",
            SignalPhase.RED_SHIFT: "spectral energy biased away from the observer (receding geometry suspected)",
            SignalPhase.NEUTRAL: "no decisive radial component in this integration window",
            SignalPhase.ANOMALOUS: "radial component does not match standard models",
        }.get(self.phase, "radial component unclear")

        dist_err = random.randint(-8, 8)
        dist_low = max(1, self.distance + dist_err - 5)
        dist_high = min(120, self.distance + dist_err + 5)

        catalog_color = "#88AAFF" if catalogued else "#FFAA44"
        catalog_text = "Catalogued — prior encounter on record" if catalogued else "Uncatalogued — not in mission archive"

        desc.extend([
            f"<b>Archive status:</b> <font color='{catalog_color}'>{catalog_text}</font>",
            f"<b>Radial readout:</b> {phase_hint}",
            f"<b>Origin class:</b> {self.source.value} (confidence: {'high' if random.random() > 0.25 else 'moderate'})",
            f"<b>Modulation family:</b> {self.signal_type.value}",
            f"<b>Range estimate:</b> {dist_low}–{dist_high} ly (nominal {self.distance} ly)",
            f"<b>Technosignature index (automated):</b> <font color='#CCCCFF'>{tech_estimate}</font>",
        ])

        desc.append(
            "<i>Operator note: classify from waveform + Doppler in the scope above. "
            "Automated indices are advisory only.</i>"
        )
        return "<br>".join(desc)

# ======================
# Game Systems
# ======================
class ResearchSystem:
    def __init__(self):
        self.available_points = 5.0
        self.research_queue = []
        self.current_research = None
        self.research_progress = 0
        self.unlocked_for_purchase = set()

    def update_research(self):
        if self.current_research:
            self.research_progress += 1
            if self.research_progress >= GameConstants.RESEARCH_COMPLETION_TURNS:
                category, key, upgrade_name = self.current_research
                self.current_research = None
                self.unlocked_for_purchase.add((category, key, upgrade_name))
                self._start_next_research()
                return (category, key, upgrade_name)
        return None

    def queue_research(self, category, key, upgrade_name):
        cost = Technology.UPGRADE_TREES[category][key][upgrade_name]["research_cost"]
        if self.available_points >= cost:
            self.research_queue.append((category, key, upgrade_name))
            self.available_points -= cost
            if not self.current_research:
                self._start_next_research()
            return True
        return False

    def _start_next_research(self):
        if self.research_queue:
            self.current_research = self.research_queue.pop(0)
            self.research_progress = 0

class DefenseSystems:
    def __init__(self):
        self.internal_stability = GameConstants.INITIAL_INTERNAL_STABILITY
        self.scrambler_level = 0
        self.retrieval_teams = 1
        self.secret_police_active = False
        self.decoys = 0
        self.teleport_used = False

    def calculate_detection_penalty(self):
        if self.internal_stability >= 80: return 0
        base_penalty = (80 - self.internal_stability) / 20.0
        penalty_reduction = self.scrambler_level * 0.5
        return max(0, base_penalty - penalty_reduction)

class GameState:
    def __init__(self):
        self.resources = GameConstants.INITIAL_RESOURCES
        self.upgrade_points = 30.0
        self.detection_level = 0
        self.threats_remaining = GameConstants.INITIAL_THREATS
        self.turns = 0
        self.game_over = False
        self.current_civ = None
        self.hunter_active = False
        self.hunter_civ = None
        self.hunter_turns_remaining = 0
        self.active_event = None
        self.catalogued = set()
        self.current_tech_estimate = "awaiting"
        self.confirmed_civs_neutralized = 0
        self.game_over_reason = ""
        self.game_over_title = ""
        self.game_over_victory = False
        self.pending_failure_resolution = False
        self.failed_weapon_label = ""
        self.decipher_attempts_remaining = GameConstants.DECIPHER_ATTEMPTS_PER_SIGNAL
        self.decipher_solved = False
        self.decipher_reveals = None

# ======================
# Title screen
# ======================
class TitleScreen(QWidget):
    def __init__(self, on_start, on_volume_change, initial_volume: float = 0.55):
        super().__init__()
        self._on_start = on_start
        self._on_volume_change = on_volume_change
        layout = QVBoxLayout(self)
        layout.setAlignment(Qt.AlignmentFlag.AlignCenter)
        layout.setSpacing(20)

        title = QLabel("THE DARK FOREST")
        title.setFont(QFont("Arial", 36, QFont.Weight.Bold))
        title.setStyleSheet("color: #e8e8f0; letter-spacing: 6px;")
        title.setAlignment(Qt.AlignmentFlag.AlignCenter)

        subtitle = QLabel(
            "Deep-space monitoring station · Classify signals · Choose silence or strike"
        )
        subtitle.setFont(QFont("Arial", 12))
        subtitle.setStyleSheet("color: #a8a8bc;")
        subtitle.setAlignment(Qt.AlignmentFlag.AlignCenter)
        subtitle.setWordWrap(True)

        start_btn = QPushButton("Begin Monitoring")
        start_btn.setMinimumSize(280, 56)
        start_btn.setFont(QFont("Arial", 14, QFont.Weight.Bold))
        start_btn.setStyleSheet("""
            QPushButton {
                background: qlineargradient(
                    x1:0, y1:0, x2:0, y2:1,
                    stop:0 #1258a0, stop:0.08 #0d3d6e, stop:1 #0d3d6e
                );
                color: #eeeef8;
                border: 1px solid rgba(255,255,255,0.10);
                border-top: 1px solid rgba(255,255,255,0.25);
                border-bottom: 1px solid rgba(0,0,0,0.5);
                border-radius: 6px;
                padding: 12px 32px;
                letter-spacing: 1px;
            }
            QPushButton:hover {
                background: qlineargradient(
                    x1:0, y1:0, x2:0, y2:1,
                    stop:0 #1a6ec0, stop:1 #0d3d6e
                );
                border-top: 1px solid rgba(255,255,255,0.38);
                color: #ffffff;
            }
            QPushButton:pressed {
                background: #082850;
                padding-top: 13px; padding-bottom: 11px;
            }
        """)
        start_btn.clicked.connect(on_start)

        volume_row = QHBoxLayout()
        volume_row.setSpacing(12)
        vol_caption = QLabel("Music volume")
        vol_caption.setStyleSheet("color: #a8a8bc;")
        self.volume_slider = QSlider(Qt.Orientation.Horizontal)
        self.volume_slider.setRange(0, 100)
        self.volume_slider.setValue(int(initial_volume * 100))
        self.volume_slider.setMaximumWidth(280)
        self.volume_slider.setToolTip("Adjust background music volume")
        self.volume_label = QLabel(f"{self.volume_slider.value()}%")
        self.volume_label.setStyleSheet("color: #c8c8d4; min-width: 36px;")
        self.volume_slider.valueChanged.connect(self._on_volume_changed)
        volume_row.addStretch()
        volume_row.addWidget(vol_caption)
        volume_row.addWidget(self.volume_slider)
        volume_row.addWidget(self.volume_label)
        volume_row.addStretch()

        self.credit_label = QLabel(
            "Music by DSTechnician · Pixabay (DRM-free)\n"
            "See media/CREDITS.md"
        )
        self.credit_label.setFont(QFont("Arial", 9))
        self.credit_label.setStyleSheet("color: #787890;")
        self.credit_label.setAlignment(Qt.AlignmentFlag.AlignCenter)

        layout.addStretch(2)
        layout.addWidget(title)
        layout.addWidget(subtitle)
        layout.addSpacing(24)
        layout.addWidget(start_btn, alignment=Qt.AlignmentFlag.AlignCenter)
        layout.addSpacing(16)
        layout.addLayout(volume_row)
        layout.addStretch(2)
        layout.addWidget(self.credit_label)
        layout.addStretch(1)

    def _on_volume_changed(self, value: int):
        self.volume_label.setText(f"{value}%")
        self._on_volume_change(value / 100.0)

# ======================
# Main Game Window
# ======================
class DarkForestGame(QMainWindow):
    def __init__(self):
        super().__init__()
        logger.info("Initializing DarkForestGame")
        self.audio = GameAudio()
        self.weapon_buttons_map = {}
        self.event_buttons = []
        self.research_buttons = {}
        self.setWindowTitle("The Dark Forest")
        self.setMinimumSize(GameConstants.MIN_WINDOW_WIDTH, GameConstants.MIN_WINDOW_HEIGHT)
        self.resize(GameConstants.WINDOW_WIDTH, GameConstants.WINDOW_HEIGHT)
        self.set_dark_theme()
        self._apply_global_stylesheet()

        self.screen_stack = QStackedWidget()
        self.setCentralWidget(self.screen_stack)

        self.title_screen = TitleScreen(
            self.start_new_game,
            self.audio.set_volume,
            initial_volume=self.audio.volume,
        )
        self.screen_stack.addWidget(self.title_screen)

        self.game_root = QWidget()
        root_grid = QGridLayout(self.game_root)
        root_grid.setContentsMargins(0, 0, 0, 0)

        self.game_panel = QWidget()
        self.main_layout = QVBoxLayout(self.game_panel)
        self.main_layout.setContentsMargins(14, 10, 14, 10)
        self.main_layout.setSpacing(10)
        root_grid.addWidget(self.game_panel, 0, 0)

        self._create_game_over_overlay()
        root_grid.addWidget(self.game_over_overlay, 0, 0)
        self.game_over_overlay.hide()

        self.screen_stack.addWidget(self.game_root)

        self.create_header()
        self.create_status_bars()
        self.create_dashboard()

        self._init_game_state()
        self.screen_stack.setCurrentWidget(self.title_screen)
        self.audio.play_title()
        logger.info("Game initialization complete")

    def _init_game_state(self):
        self.state = GameState()
        self.tech = Technology()
        self.research = ResearchSystem()
        self.defenses = DefenseSystems()
        Technology.UPGRADE_TREES[TechCategory.SPECIAL]["Unique Signals"]["Decode Ghost Signal"]["hidden"] = True

    def _create_game_over_overlay(self):
        self.game_over_overlay = QFrame()
        self.game_over_overlay.setStyleSheet(
            "QFrame { background-color: rgba(8, 8, 18, 0.92); border: 1px solid #4a4a62; }"
        )
        overlay_layout = QVBoxLayout(self.game_over_overlay)
        overlay_layout.setAlignment(Qt.AlignmentFlag.AlignCenter)
        overlay_layout.setSpacing(16)

        self.game_over_title_label = QLabel()
        self.game_over_title_label.setFont(QFont("Arial", 28, QFont.Weight.Bold))
        self.game_over_title_label.setAlignment(Qt.AlignmentFlag.AlignCenter)

        self.game_over_body_label = QLabel()
        self.game_over_body_label.setFont(QFont("Arial", 12))
        self.game_over_body_label.setWordWrap(True)
        self.game_over_body_label.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.game_over_body_label.setStyleSheet("color: #c8c8d8; max-width: 520px;")

        btn_row = QHBoxLayout()
        btn_row.setSpacing(16)
        self.restart_btn = QPushButton("New Mission")
        self.restart_btn.setMinimumSize(180, 48)
        self.restart_btn.setFont(QFont("Arial", 11, QFont.Weight.Bold))
        self._style_colored_button(self.restart_btn, "green")
        self.restart_btn.clicked.connect(self.start_new_game)

        self.menu_btn = QPushButton("Main Menu")
        self.menu_btn.setMinimumSize(180, 48)
        self.menu_btn.setFont(QFont("Arial", 11, QFont.Weight.Bold))
        self._style_colored_button(self.menu_btn, "gray")
        self.menu_btn.clicked.connect(self.return_to_title)

        btn_row.addWidget(self.restart_btn)
        btn_row.addWidget(self.menu_btn)

        overlay_layout.addStretch(2)
        overlay_layout.addWidget(self.game_over_title_label)
        overlay_layout.addWidget(self.game_over_body_label)
        overlay_layout.addLayout(btn_row)
        overlay_layout.addStretch(2)

    def start_new_game(self):
        logger.info("Starting new game")
        self.game_over_overlay.hide()
        self._init_game_state()
        self.log_display.clear()
        self.signal_scope.clear()
        self.screen_stack.setCurrentWidget(self.game_root)
        self.audio.play_gameplay()
        self.next_turn()

    def return_to_title(self):
        logger.info("Returning to title screen")
        self.game_over_overlay.hide()
        self.signal_scope.set_animation_enabled(False)
        self.screen_stack.setCurrentWidget(self.title_screen)
        self.audio.play_title()

    def _advance_after_action(self):
        """Advance the turn unless the mission has ended."""
        self._update_ui()
        if self.state.game_over:
            return
        self.next_turn()

    def _apply_global_stylesheet(self):
        self.setStyleSheet("""
            QWidget {
                color: #ececf2;
            }
            QLabel {
                color: #ececf2;
            }
            QGroupBox {
                font-weight: bold;
                border: 1px solid #4a4a62;
                border-radius: 6px;
                margin-top: 12px;
                padding: 10px 6px 6px 6px;
                color: #f0f0f6;
            }
            QGroupBox::title {
                subcontrol-origin: margin;
                left: 12px;
                padding: 0 6px;
                color: #f0f0f6;
            }
            QTextEdit {
                color: #f4f4f8;
                background-color: #1c1c2c;
                border: 1px solid #4a4a62;
            }
            QProgressBar {
                border: 1px solid #555;
                border-radius: 4px;
                text-align: center;
                min-height: 22px;
                color: #ffffff;
            }
            QPushButton {
                color: #eeeef8;
            }
            QPushButton:disabled {
                color: #666680;
                background: #2a2a38;
                border: 1px solid #3a3a50;
            }
            QGroupBox QGroupBox {
                margin-top: 8px;
                padding: 4px 2px 2px 2px;
                font-size: 9pt;
            }
            QGroupBox QGroupBox::title {
                color: #d8d8e4;
            }
        """)

    def create_dashboard(self):
        """Single-screen layout: signal + ops | log; security | research."""
        center_row = QHBoxLayout()
        center_row.setSpacing(12)

        left_column = QVBoxLayout()
        left_column.setSpacing(10)
        self.create_signal_display()
        self.create_operations_panel()
        left_column.addWidget(self.signal_group, stretch=3)
        left_column.addWidget(self.operations_group, stretch=0)

        left_widget = QWidget()
        left_widget.setLayout(left_column)
        center_row.addWidget(left_widget, stretch=17)

        self.create_log()
        self.log_group.setMaximumWidth(400)
        center_row.addWidget(self.log_group, stretch=5)

        bottom_row = QHBoxLayout()
        bottom_row.setSpacing(12)
        self.create_internal_security_panel()
        self.create_research_panel()
        bottom_row.addWidget(self.security_group, stretch=2)
        bottom_row.addWidget(self.research_group, stretch=9)

        self.main_layout.addLayout(center_row, stretch=4)
        self.main_layout.addLayout(bottom_row, stretch=6)

    def set_dark_theme(self):
        dark_palette = QPalette()
        cr = QPalette.ColorRole
        dark_palette.setColor(cr.Window, QColor(22, 22, 34))
        dark_palette.setColor(cr.WindowText, QColor(236, 236, 242))
        dark_palette.setColor(cr.Base, QColor(28, 28, 42))
        dark_palette.setColor(cr.AlternateBase, QColor(38, 38, 52))
        dark_palette.setColor(cr.ToolTipBase, Qt.GlobalColor.white)
        dark_palette.setColor(cr.ToolTipText, Qt.GlobalColor.black)
        dark_palette.setColor(cr.Text, QColor(236, 236, 242))
        dark_palette.setColor(cr.Button, QColor(48, 48, 72))
        dark_palette.setColor(cr.ButtonText, QColor(244, 244, 248))
        dark_palette.setColor(cr.PlaceholderText, QColor(180, 180, 195))
        dark_palette.setColor(cr.BrightText, Qt.GlobalColor.red)
        dark_palette.setColor(cr.Highlight, QColor(100, 50, 150))
        dark_palette.setColor(cr.HighlightedText, Qt.GlobalColor.white)
        self.setPalette(dark_palette)

    def create_header(self):
        header_layout = QHBoxLayout()
        self.turn_label = QLabel()
        self.turn_label.setFont(QFont("Arial", 12, QFont.Weight.Bold))
        self.turn_label.setStyleSheet("color: #f4f4f8;")
        
        self.resource_label = QLabel()
        self.resource_label.setFont(QFont("Arial", 12))
        self.resource_label.setStyleSheet("color: cyan;")

        self.upgrade_points_label = QLabel()
        self.upgrade_points_label.setFont(QFont("Arial", 12))
        self.upgrade_points_label.setStyleSheet("color: gold;")

        self.threat_label = QLabel()
        self.threat_label.setFont(QFont("Arial", 12))
        self.threat_label.setStyleSheet("color: orange;")

        self.catalogue_label = QLabel()
        self.catalogue_label.setFont(QFont("Arial", 11))
        self.catalogue_label.setStyleSheet("color: #88AAFF;")

        header_layout.addWidget(self.turn_label)
        header_layout.addWidget(self.resource_label)
        header_layout.addWidget(self.upgrade_points_label)
        header_layout.addWidget(self.threat_label)
        header_layout.addWidget(self.catalogue_label)
        self.main_layout.addLayout(header_layout)

        self.mission_label = QLabel(
            "Protocol: read waveform + Doppler · decipher frequency peaks for verified intel · "
            "neutralize uncatalogued technosignatures when you confirm them"
        )
        self.mission_label.setWordWrap(True)
        self.mission_label.setStyleSheet("color: #c8c8d4; font-style: italic; padding: 2px 0 6px 0;")
        self.main_layout.addWidget(self.mission_label)

    def create_status_bars(self):
        status_layout = QHBoxLayout()
        
        detection_group = QGroupBox("Detection Level")
        detection_vbox = QVBoxLayout()
        self.detection_bar = QProgressBar()
        self.detection_bar.setRange(0, 100)
        self.detection_bar.setFormat("%p%")
        self.detection_bar.setStyleSheet(
            "QProgressBar { border: 1px solid #555; border-radius: 4px; text-align: center; color: #fff; "
            "background-color: #1a1a28; } "
            "QProgressBar::chunk { background-color: #e05555; }"
        )
        detection_vbox.addWidget(self.detection_bar)
        detection_group.setLayout(detection_vbox)
        status_layout.addWidget(detection_group)

        stability_group = QGroupBox("Universe Stability")
        stability_vbox = QVBoxLayout()
        self.stability_bar = QProgressBar()
        self.stability_bar.setRange(0, 100)
        self.stability_bar.setFormat("Stability: %p%")
        stability_vbox.addWidget(self.stability_bar)
        stability_group.setLayout(stability_vbox)
        status_layout.addWidget(stability_group)

        internal_stability_group = QGroupBox("Internal Stability")
        internal_vbox = QVBoxLayout()
        self.internal_stability_bar = QProgressBar()
        self.internal_stability_bar.setRange(0, 100)
        self.internal_stability_bar.setFormat("Loyalty: %p%")
        internal_vbox.addWidget(self.internal_stability_bar)
        internal_stability_group.setLayout(internal_vbox)
        status_layout.addWidget(internal_stability_group)

        self.main_layout.addLayout(status_layout)

    def create_signal_display(self):
        self.signal_group = QGroupBox("Signal Analysis")
        self.signal_group.setFont(QFont("Arial", 10, QFont.Weight.Bold))
        signal_layout = QVBoxLayout()
        self.signal_scope = SignalScopeWidget()
        self.scope_legend = QLabel(
            "Trace key: "
            "<span style='color:#ff7868'>natural</span> · "
            "<span style='color:#66e686'>simple pulse</span> · "
            "<span style='color:#6e96ff'>complex beat</span> · "
            "<span style='color:#e878ff'>stepped math</span> · "
            "<span style='color:#ffe65a'>broadcast envelope</span> · "
            "<span style='color:#aab4ff'>echo decay</span>"
        )
        self.scope_legend.setTextFormat(Qt.TextFormat.RichText)
        self.scope_legend.setStyleSheet("color: #a8a8b8; font-size: 9pt; padding: 2px 4px;")
        self.signal_display = QLabel()
        self.signal_display.setWordWrap(True)
        self.signal_display.setFont(QFont("Courier New", 10))
        self.signal_display.setStyleSheet("color: #e4e4ec; padding: 4px;")
        self.signal_display.setTextFormat(Qt.TextFormat.RichText)
        self.signal_display.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Minimum)
        decipher_row = QHBoxLayout()
        self.decipher_btn = QPushButton("Open Frequency Analyzer")
        self.decipher_btn.setMinimumHeight(40)
        self._style_colored_button(self.decipher_btn, "cyan")
        self.decipher_btn.clicked.connect(self._open_decipher)
        self._set_floating_tooltip(
            self.decipher_btn,
            "Match the spectrogram peaks to a modulation class.\n"
            f"Success: verified intel (+{GameConstants.DECIPHER_SUCCESS_RP} RP).\n"
            f"Failure: +{GameConstants.DECIPHER_FAIL_DETECTION} detection "
            f"({GameConstants.DECIPHER_ATTEMPTS_PER_SIGNAL} tries per signal).",
        )
        decipher_row.addWidget(self.decipher_btn)
        decipher_row.addStretch()

        self.decipher_panel = DecipherPanel()
        self.decipher_panel.hide()
        self.decipher_panel.guess_submitted.connect(self._on_decipher_guess)
        self.decipher_panel.panel_closed.connect(self._close_decipher_panel)
        self._style_colored_button(self.decipher_panel.close_btn, "gray")
        self.decipher_panel.close_btn.setMinimumHeight(40)
        self.decipher_panel.close_btn.setFont(QFont("Arial", 10, QFont.Weight.Bold))

        signal_layout.addWidget(self.signal_scope, stretch=3)
        signal_layout.addWidget(self.scope_legend, stretch=0)
        signal_layout.addLayout(decipher_row)
        signal_layout.addWidget(self.decipher_panel, stretch=0)
        signal_layout.addWidget(self.signal_display, stretch=1)
        self.signal_group.setLayout(signal_layout)

    def create_operations_panel(self):
        self.operations_group = QGroupBox("Operations")
        ops_layout = QVBoxLayout()
        ops_layout.setSpacing(8)

        self.weapon_buttons_layout = QHBoxLayout()
        self.weapon_buttons_layout.setSpacing(8)
        weapons = [
            ("Do Nothing", WeaponType.NONE, "gray"),
            ("Quantum Spy", WeaponType.QUANTUM_SPY, "purple"),
            ("Stealth Probe", WeaponType.STEALTH_PROBE, "blue"),
            ("Relativistic Strike", WeaponType.RELATIVISTIC_STRIKE, "orange"),
            ("Dimensional Collapse", WeaponType.DIMENSIONAL_COLLAPSE, "red"),
        ]
        for text, weapon_type, color in weapons:
            btn = QPushButton(text)
            self._style_colored_button(btn, color)
            btn.setMinimumHeight(56)
            btn.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
            desc = Technology.WEAPON_DESCRIPTIONS.get(weapon_type, "")
            self._set_floating_tooltip(btn, desc)
            btn.clicked.connect(lambda _, wt=weapon_type: self.use_weapon(wt))
            self.weapon_buttons_layout.addWidget(btn)
            self.weapon_buttons_map[weapon_type] = btn

        self.event_buttons_layout = QHBoxLayout()
        self.event_buttons_layout.setSpacing(8)

        ops_layout.addLayout(self.weapon_buttons_layout)
        ops_layout.addLayout(self.event_buttons_layout)
        self.operations_group.setLayout(ops_layout)

    def create_internal_security_panel(self):
        self.security_group = QGroupBox("Internal Security")
        layout = QHBoxLayout()
        layout.setSpacing(16)

        actions_group = QGroupBox("Actions")
        self.actions_layout = QVBoxLayout()
        self.actions_layout.setSpacing(6)

        self.scramble_btn = QPushButton("Upgrade Scramblers")
        self.scramble_btn.clicked.connect(self.upgrade_scramblers)
        self.police_btn = QPushButton("Secret Police")
        self.police_btn.clicked.connect(self.establish_secret_police)
        self.retrieve_btn = QPushButton("Retrieval Team")
        self.retrieve_btn.clicked.connect(self.deploy_retrieval_team)

        self._style_colored_button(self.scramble_btn, "teal")
        self._style_colored_button(self.police_btn, "purple")
        self._style_colored_button(self.retrieve_btn, "green")
        for btn in (self.scramble_btn, self.police_btn, self.retrieve_btn):
            btn.setMinimumHeight(48)
            btn.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
            self.actions_layout.addWidget(btn)

        actions_group.setLayout(self.actions_layout)
        layout.addWidget(actions_group, stretch=2)

        status_group = QGroupBox("Defense Status")
        status_layout = QVBoxLayout()
        self.scrambler_level_label = QLabel()
        self.secret_police_status_label = QLabel()
        self.retrieval_teams_label = QLabel()
        self.decoys_label = QLabel()
        for lbl in (
            self.scrambler_level_label, self.secret_police_status_label,
            self.retrieval_teams_label, self.decoys_label,
        ):
            lbl.setStyleSheet("color: #e0e0ea; padding: 2px 0;")
            status_layout.addWidget(lbl)
        status_layout.addStretch()
        status_group.setLayout(status_layout)
        layout.addWidget(status_group, stretch=1)

        self.security_group.setLayout(layout)

    def create_research_panel(self):
        self.research_group = QGroupBox("Research & Development")
        outer = QVBoxLayout()
        outer.setSpacing(6)

        status_row = QHBoxLayout()
        self.research_points_label = QLabel()
        self.research_points_label.setFont(QFont("Arial", 11, QFont.Weight.Bold))
        self.current_research_label = QLabel()
        self.research_queue_label = QLabel("Queue: —")
        self.research_queue_label.setStyleSheet("color: #d8d8e4;")
        status_row.addWidget(self.research_points_label)
        status_row.addSpacing(24)
        status_row.addWidget(self.current_research_label, stretch=1)
        status_row.addWidget(self.research_queue_label, stretch=2)
        outer.addLayout(status_row)

        trees_row = QHBoxLayout()
        trees_row.setSpacing(8)

        for category, sub_tree in Technology.UPGRADE_TREES.items():
            category_group = QGroupBox(category.value)
            if category == TechCategory.WEAPONS:
                category_layout = QHBoxLayout()
                category_layout.setSpacing(6)
            else:
                category_layout = QVBoxLayout()
                category_layout.setSpacing(4)

            for key, upgrades in sub_tree.items():
                group_title = key.value if isinstance(key, Enum) else str(key)
                if category == TechCategory.WEAPONS and isinstance(key, WeaponType):
                    short_titles = {
                        WeaponType.QUANTUM_SPY: "Quantum",
                        WeaponType.STEALTH_PROBE: "Stealth",
                        WeaponType.RELATIVISTIC_STRIKE: "Relativistic",
                        WeaponType.DIMENSIONAL_COLLAPSE: "Dimensional",
                    }
                    group_title = short_titles.get(key, group_title)

                group = QGroupBox(group_title)
                group.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Preferred)
                btn_col = QVBoxLayout()
                btn_col.setSpacing(3)
                btn_col.setContentsMargins(4, 4, 4, 4)
                for upgrade_name, data in upgrades.items():
                    btn = QPushButton()
                    btn.setMinimumHeight(28)
                    btn.setMaximumHeight(30)
                    btn.setFont(QFont("Arial", 8))
                    btn.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
                    self.research_buttons[(category, key, upgrade_name)] = btn
                    btn_col.addWidget(btn)
                group.setLayout(btn_col)
                category_layout.addWidget(group)

            if category != TechCategory.WEAPONS:
                category_layout.addStretch()
            category_group.setLayout(category_layout)
            stretch = 5 if category == TechCategory.WEAPONS else 1
            trees_row.addWidget(category_group, stretch=stretch)

        outer.addLayout(trees_row, stretch=1)
        self.research_group.setLayout(outer)

    def create_log(self):
        self.log_group = QGroupBox("Event Log")
        log_layout = QVBoxLayout()
        self.log_display = QTextEdit()
        self.log_display.setReadOnly(True)
        self.log_display.setFont(QFont("Courier New", 10))
        self.log_display.setStyleSheet("background-color: #1c1c2c; color: #f4f4f8; border: 1px solid #4a4a62;")
        self.log_display.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Expanding)
        log_layout.addWidget(self.log_display)
        self.log_group.setLayout(log_layout)

    def next_turn(self):
        if self.state.game_over: return
        
        self.state.turns += 1
        self.state.active_event = None
        logger.info(f"Starting turn {self.state.turns}")
        
        if self.state.hunter_active:
            self.state.current_civ = self.state.hunter_civ
            self.state.hunter_turns_remaining -= 1
        elif random.random() < GameConstants.SPECIAL_EVENT_CHANCE:
            event_type = random.choices(
                [EventType.GHOST_SIGNAL, EventType.SPY_PROBE, EventType.TOMB_WORLD],
                weights=[0.5, 0.4, GameConstants.TOMB_WORLD_CHANCE], k=1
            )[0]
            self.state.active_event = SpecialEvent(event_type)
            self.state.current_civ = self.state.active_event
            self.log_message(f"<font color='yellow'>Anomalous signal detected: {event_type.value}</font>")
        else:
            self.state.current_civ = Civilization()

        if self.state.current_civ:
            self.state.current_tech_estimate = assess_technosignature(self.state.current_civ)

        self.state.decipher_solved = False
        self.state.decipher_reveals = None
        self.state.decipher_attempts_remaining = GameConstants.DECIPHER_ATTEMPTS_PER_SIGNAL
        self.decipher_panel.hide_panel()

        self._process_turn_events()
        self._update_ui()
        self._check_game_over()

    def use_weapon(self, weapon_type: WeaponType, desperation: bool = False):
        if self.state.game_over or not self.state.current_civ:
            return
        if self.state.pending_failure_resolution and not desperation:
            return

        civ = self.state.current_civ
        cost, effectiveness = self._compute_weapon_cost(civ, weapon_type)
        if desperation and weapon_type == WeaponType.DIMENSIONAL_COLLAPSE:
            effectiveness = min(100, effectiveness + GameConstants.DESPERATION_COLLAPSE_BONUS)

        if weapon_type != WeaponType.NONE and self.state.resources < cost:
            self.log_message(f"<font color='red'>Not enough resources for {weapon_type.value}.</font>")
            return

        if effectiveness == 0 and weapon_type != WeaponType.NONE:
            self.log_message(f"<font color='red'>{weapon_type.value} is ineffective against this target's traits.</font>")
            return

        if weapon_type == WeaponType.NONE:
            self.log_message("<font color='gray'>No action taken. Signal logged to archive.</font>")
            fp = signal_fingerprint(civ) if hasattr(civ, "phase") else None
            was_uncatalogued = bool(fp and fp not in self.state.catalogued)
            if civ.is_threat and random.random() < GameConstants.INACTION_THREAT_CHANCE:
                self.state.threats_remaining += 1
                self.log_message("<font color='red'>Inaction has allowed a latent threat to escalate!</font>")
            elif getattr(civ, "is_civilization", False) and was_uncatalogued:
                if random.random() < GameConstants.SPARE_CIV_THREAT_CHANCE:
                    self.state.threats_remaining += 1
                    self.log_message(
                        "<font color='red'>An uncatalogued technosignature was left intact — "
                        "strategic risk increased.</font>"
                    )
            if fp:
                self.state.catalogued.add(fp)
            if not self.state.hunter_active:
                self.next_turn()
            else:
                self.log_message("<font color='red'>You cannot ignore a Hunter! It continues its approach.</font>")
                self.next_turn()
            return

        self.state.resources -= cost
        self.animate_resource_change(-cost)
        if weapon_type == WeaponType.DIMENSIONAL_COLLAPSE:
            stability_cost = random.randint(5, 15)
            stability_cost = max(1, int(stability_cost * self.tech.dimensional_stability_multiplier()))
            self.tech.universe_stability -= stability_cost
            self.log_message(f"<font color='orange'>Universe stability decreased by {stability_cost}</font>")

        detection_increase = 30 if civ.is_powerful else 10 if random.random() < 0.3 else 0
        if weapon_type == WeaponType.STEALTH_PROBE and detection_increase == 0 and random.random() < 0.4:
            detection_increase = 8
        detection_increase *= self.tech.weapon_detection_multiplier(weapon_type)
        if "Improved Cloaking" in self.tech.purchased_upgrades["Core Systems"]:
            detection_increase *= 0.9
        detection_increase = int(detection_increase)
            
        if hasattr(civ, "phase"):
            self.state.catalogued.add(signal_fingerprint(civ))

        success = random.randint(1, 100) <= effectiveness
        if success:
            self._log_weapon_intel(civ, weapon_type)
            if civ.is_hunter:
                if self.defenses.decoys > 0:
                    self.defenses.decoys -= 1
                    self.log_message("<font color='cyan'>A decoy was destroyed, saving you from the Hunter's attack!</font>")
                else:
                    self.log_message("<font color='lime'><b>HUNTER DESTROYED!</b> You are safe... for now.</font>")
                    self.state.hunter_active = False
                    self.state.hunter_civ = None
            elif getattr(civ, "is_civilization", False):
                self.state.confirmed_civs_neutralized += 1
                self._grant_strike_civ_bonuses(weapon_type)
                if civ.is_threat:
                    self.state.threats_remaining -= 1
                    self.log_message(
                        f"<font color='lime'>Strike confirmed technosignature. "
                        f"{weapon_type.value} neutralized a hostile civilization.</font>"
                    )
                else:
                    self.log_message(
                        f"<font color='yellow'>Strike confirmed technosignature, but post-action "
                        f"review suggests limited strategic value.</font>"
                    )
                    self.defenses.internal_stability = max(0, self.defenses.internal_stability - 5)
                    self.log_message("<font color='orange'>Internal stability fell — possible false positive.</font>")
            else:
                self.log_message(
                    f"<font color='gray'>Action completed. No technosignature confirmed — likely natural source.</font>"
                )

            if detection_increase > 0:
                self.state.detection_level = min(GameConstants.MAX_DETECTION_LEVEL, self.state.detection_level + detection_increase)
        else:
            if desperation:
                self.log_message(
                    "<font color='red'><b>Emergency collapse failed.</b> The target endures — "
                    "the sector will not forget this energy signature.</font>"
                )
                self.state.detection_level = min(
                    GameConstants.MAX_DETECTION_LEVEL,
                    self.state.detection_level + 25,
                )
                if civ.is_threat:
                    self.state.threats_remaining += 1
                self._check_game_over()
                if not self.state.game_over:
                    self._advance_after_action()
                return

            self.state.failed_weapon_label = weapon_type.value
            self.state.pending_failure_resolution = True
            self.log_message(
                f"<font color='red'><b>Failure!</b> {weapon_type.value} did not neutralize the signal.</font>"
            )
            self.log_message(
                "<font color='orange'>Command demands a decision: authorize emergency dimensional collapse "
                "or hold position and wait it out.</font>"
            )
            if civ.is_threat:
                self.state.detection_level = min(
                    GameConstants.MAX_DETECTION_LEVEL,
                    self.state.detection_level + 20,
                )
            self._update_ui()
            return

        if self.state.game_over:
            return
        if not self.state.hunter_active:
            self.disable_buttons()
            QTimer.singleShot(1000, self.next_turn)
        else:
            self.next_turn()

    def handle_failure_choice(self, choice: str):
        if not self.state.pending_failure_resolution or self.state.game_over:
            return
        civ = self.state.current_civ
        self.state.pending_failure_resolution = False

        if choice == "Emergency Dimensional Collapse":
            cost, _ = self._compute_weapon_cost(civ, WeaponType.DIMENSIONAL_COLLAPSE)
            if self.state.resources < cost:
                self.log_message(
                    "<font color='red'>Insufficient resources for emergency dimensional collapse.</font>"
                )
                self.state.pending_failure_resolution = True
                self._update_ui()
                return
            self.log_message(
                "<font color='red'><b>EMERGENCY AUTHORIZATION</b> — dimensional collapse initiated.</font>"
            )
            self.use_weapon(WeaponType.DIMENSIONAL_COLLAPSE, desperation=True)
            return

        if choice == "Wait It Out":
            self.log_message(
                "<font color='gray'>You hold fire. The signal remains on scope — unresolved.</font>"
            )
            self.state.detection_level = min(
                GameConstants.MAX_DETECTION_LEVEL,
                self.state.detection_level + GameConstants.FAILURE_WAIT_DETECTION_BONUS,
            )
            if getattr(civ, "is_threat", False) and random.random() < 0.55:
                self.state.threats_remaining += 1
                self.log_message(
                    "<font color='red'>The threat matrix worsens while you hesitate.</font>"
                )
            elif getattr(civ, "is_civilization", False) and random.random() < 0.35:
                self.state.threats_remaining += 1
                self.log_message(
                    "<font color='orange'>An uncatalogued technosignature gains strategic momentum.</font>"
                )
            self._check_game_over()
            if not self.state.game_over:
                self._advance_after_action()

    def handle_event_choice(self, choice):
        event = self.state.active_event
        if not event:
            return

        if event.event_type == EventType.GHOST_SIGNAL:
            if choice == "Investigate":
                event.stage = 1
                gain = random.randint(100, 250)
                self.state.resources += gain
                self.log_message(f"<font color='lime'>Probe reveals a destroyed system. Recovered {gain} resources from debris.</font>")
                self.log_message("<font color='green'>The ghost signal's data is available under Special Projects in Research.</font>")
                Technology.UPGRADE_TREES[TechCategory.SPECIAL]["Unique Signals"]["Decode Ghost Signal"]["hidden"] = False
                self._advance_after_action()
            elif choice == "Ignore":
                self.log_message("<font color='gray'>The anomalous signal is dismissed as a natural phenomenon.</font>")
                self._advance_after_action()

        elif event.event_type == EventType.SPY_PROBE:
            if choice == "Attack":
                self.log_message("<font color='orange'>You destroy the probe. The energy signature will increase your detection level.</font>")
                self.state.detection_level = min(100, self.state.detection_level + 15)
                self._advance_after_action()
            elif choice == "Ignore":
                self.log_message("<font color='gray'>You choose to ignore the probe, hoping it is friendly... or blind.</font>")
                if random.random() < 0.1:
                    self.log_message("<font color='red'><b>CRISIS!</b> The probe broadcasts your location!</font>")
                    self.state.detection_level = GameConstants.MAX_DETECTION_LEVEL
                    self._check_game_over()
                else:
                    self.log_message("It seems nothing has come of it.")
                self._advance_after_action()
            elif choice == "Contact":
                self.log_message("<font color='cyan'>You send a simple, peaceful message to the probe...</font>")
                if random.random() < 0.7 or self.tech.universe_stability < 100:
                    self.log_message(
                        "<font color='orange'>The probe immediately accelerates and vanishes. "
                        "Your message was not received... or was ignored.</font>"
                    )
                else:
                    self._end_game(
                        "First Contact",
                        "The probe answered with peace. A coalition offers protection — "
                        "your civilization survives by choosing hope over the chain of suspicion.",
                        True,
                        "<font color='lime'><b>FIRST CONTACT!</b> The probe responds with a message of peace.</font>",
                    )
                self._advance_after_action()

        elif event.event_type == EventType.TOMB_WORLD:
            if choice == "Destroy":
                self.log_message("<font color='orange'>You destroy the tomb world. The resulting subspace shockwave is... concerning.</font>")
                if random.random() < 0.25:
                    self.log_message("<font color='red'><b>DISASTER!</b> A chain reaction has destabilized your home system!</font>")
                    self.defenses.internal_stability = max(0, self.defenses.internal_stability - 50)                
                    self._advance_after_action()
            elif choice == "Ignore":
                self.log_message("<font color='gray'>You leave the tomb world undisturbed.</font>")
                self._advance_after_action()
            elif choice == "Investigate":
                self._end_game(
                    "A New Path",
                    "The tomb world's data core is yours. A fallen empire's knowledge "
                    "redirects your civilization — the old mission ends here.",
                    True,
                    "<font color='purple'><b>A NEW PATH...</b> Your teams retrieve the data core.</font>",
                )
                self._advance_after_action()

    def queue_research_action(self, category, key, upgrade_name):
        if self.research.queue_research(category, key, upgrade_name):
            self.log_message(f"<font color='blue'>Queued research: {upgrade_name}</font>")
        else:
            self.log_message("<font color='red'>Not enough research points!</font>")
        self._update_research_ui()
    
    def purchase_upgrade_action(self, category, key, upgrade_name):
        cost = Technology.UPGRADE_TREES[category][key][upgrade_name]["upgrade_cost"]
        if self.state.upgrade_points >= cost:
            self.state.upgrade_points -= cost
            self.tech.apply_upgrade(category, key, upgrade_name)
            self.log_message(f"<font color='gold'>Purchased upgrade: {upgrade_name}</font>")

            if upgrade_name == "Decode Ghost Signal":
                self.log_message("<font color='red'><b>The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked.</b></font>")
                self.state.threats_remaining += 1
            
            self._update_ui()
        else:
            self.log_message("<font color='red'>Not enough Upgrade Points to purchase this.</font>")

    def upgrade_scramblers(self):
        cost = 75
        if self.state.resources >= cost and self.defenses.scrambler_level < 3:
            self.state.resources -= cost
            self.defenses.scrambler_level += 1
            self.log_message("<font color='cyan'>Signal scramblers upgraded.</font>")
            self._update_ui()
        elif self.defenses.scrambler_level >= 3:
            self.log_message("<font color='yellow'>Signal scramblers are at maximum level.</font>")
        else:
            self.log_message("<font color='red'>Not enough resources.</font>")

    def establish_secret_police(self):
        cost = 150
        if self.state.resources >= cost and not self.defenses.secret_police_active:
            self.state.resources -= cost
            self.defenses.secret_police_active = True
            self.defenses.internal_stability = min(100, self.defenses.internal_stability + 20)
            self.log_message("<font color='cyan'>Secret police established. Internal stability increased.</font>")
            self._update_ui()
        elif self.defenses.secret_police_active:
            self.log_message("<font color='yellow'>Secret police are already active.</font>")
        else:
            self.log_message("<font color='red'>Not enough resources.</font>")

    def deploy_retrieval_team(self):
        cost = 50
        if self.state.resources >= cost:
            self.state.resources -= cost
            if random.random() < 0.6:
                recovered_resources = random.randint(20, 80)
                self.state.resources += recovered_resources
                self.log_message(f"<font color='lime'>Retrieval team recovered materials worth {recovered_resources} resources!</font>")
            else:
                self.log_message("<font color='orange'>Retrieval team found nothing of value.</font>")
            self._update_ui()
        else:
            self.log_message("<font color='red'>Not enough resources.</font>")
            
    def build_decoy(self):
        cost = 100
        if self.state.resources >= cost:
            self.state.resources -= cost
            self.defenses.decoys += 1
            self.log_message("<font color='cyan'>Constructed one high-energy decoy.</font>")
            self._update_ui()
        else:
            self.log_message("<font color='red'>Not enough resources to build a decoy.</font>")
            
    def emergency_teleport(self):
        cost = 250
        if self.state.resources >= cost and not self.defenses.teleport_used:
            self.state.resources -= cost
            self.defenses.teleport_used = True
            self.state.hunter_active = False
            self.state.hunter_civ = None
            self.defenses.internal_stability = max(0, self.defenses.internal_stability - 20)
            self.log_message("<font color='purple'><b>Emergency Teleport Activated!</b> The Hunter has lost your trail, but the massive energy expenditure has destabilized your society.</font>")
            self.next_turn()
        else:
            self.log_message("<font color='red'>Cannot activate teleport. Check resources or if it has already been used.</font>")

    def _process_turn_events(self):
        self.state.resources += GameConstants.RESOURCES_PER_TURN
        self.research.available_points += GameConstants.RESEARCH_POINTS_PER_TURN
        self.state.upgrade_points += GameConstants.UPGRADE_POINTS_PER_TURN
        if self.state.turns <= 2 or self.state.turns % 10 == 0:
            self.log_message(
                f"<font color='#a0a0b0'>Income: +{GameConstants.RESOURCES_PER_TURN} res, "
                f"+{GameConstants.RESEARCH_POINTS_PER_TURN} RP, +{GameConstants.UPGRADE_POINTS_PER_TURN} UP.</font>"
            )

        completed_research = self.research.update_research()
        if completed_research:
            c, k, u = completed_research
            self.log_message(f"<font color='green'>Research complete: {u}. Ready to purchase.</font>")

        if self.state.hunter_active and self.state.hunter_turns_remaining <= 0:
            self.log_message("<font color='red'><b>FAILURE! The Hunter tracked you down!</b></font>")
            self.state.detection_level = GameConstants.MAX_DETECTION_LEVEL
            self.state.hunter_active = False

        if not self.state.hunter_active and self.state.detection_level >= GameConstants.HUNTER_SPAWN_THRESHOLD:
            if random.random() < GameConstants.HUNTER_SPAWN_CHANCE:
                self.state.hunter_active = True
                self.state.hunter_civ = Civilization(is_hunter=True)
                self.state.hunter_turns_remaining = GameConstants.HUNTER_DURATION_TURNS
                self.log_message(f"<font color='red'><b>WARNING! Your activity has attracted a HUNTER! It will track you for {GameConstants.HUNTER_DURATION_TURNS} turns.</b></font>")
                self.state.current_civ = self.state.hunter_civ
        
        detection_penalty = self.defenses.calculate_detection_penalty()
        if detection_penalty > 0:
            self.state.detection_level = min(GameConstants.MAX_DETECTION_LEVEL, self.state.detection_level + detection_penalty)
            self.log_message(f"<font color='orange'>Low internal stability increased detection level by {detection_penalty:.1f}!</font>")

        if not self.defenses.secret_police_active and self.state.turns > 1:
            self.defenses.internal_stability = max(0, self.defenses.internal_stability - random.randint(1,3))

    def _end_game(self, title: str, body: str, victory: bool, log_html: str):
        self.state.game_over = True
        self.state.game_over_title = title
        self.state.game_over_reason = body
        self.state.game_over_victory = victory
        self.log_message(log_html)
        self._show_game_over_overlay()

    def _show_game_over_overlay(self):
        self.state.pending_failure_resolution = False
        self.disable_buttons()
        self._clear_choice_buttons()
        self.signal_scope.set_animation_enabled(False)
        self.game_over_title_label.setText(self.state.game_over_title)
        color = "#88ff88" if self.state.game_over_victory else "#ff8888"
        self.game_over_title_label.setStyleSheet(f"color: {color};")
        self.game_over_body_label.setText(self.state.game_over_reason)
        self.game_over_overlay.show()
        self.game_over_overlay.raise_()

    def _check_game_over(self):
        if self.state.game_over:
            return
        if self.state.threats_remaining <= 0:
            self._end_game(
                "Mission Complete",
                "All catalogued latent threats in this sector have been neutralized. "
                "The forest is quiet — for now.",
                True,
                "<font color='lime'>VICTORY! All imminent threats neutralized.</font>",
            )
        elif self.state.detection_level >= GameConstants.MAX_DETECTION_LEVEL:
            self._end_game(
                "Detected",
                "A superior civilization has fixed your coordinates. "
                "There is no second chance in the dark.",
                False,
                "<font color='red'>DISASTER! A powerful civilization has detected you!</font>",
            )
        elif self.state.resources < 0:
            self._end_game(
                "Resources Exhausted",
                "Your empire can no longer fund the watch. The silence you kept breaks.",
                False,
                "<font color='red'>GAME OVER! You have exhausted your resources.</font>",
            )
        elif self.tech.universe_stability <= 0:
            self._end_game(
                "Universe Collapse",
                "Too many dimensional wounds. Reality unraveled — everyone loses.",
                False,
                "<font color='red'>UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone.</font>",
            )

    def _update_ui(self):
        self.turn_label.setText(f"Turn: {self.state.turns}")
        self.resource_label.setText(f"Resources: {self.state.resources:.1f}")
        self.upgrade_points_label.setText(f"Upgrade Points: {self.state.upgrade_points:.1f}")
        self.threat_label.setText(f"Latent threats: {self.state.threats_remaining}")
        self.catalogue_label.setText(
            f"Catalogued: {len(self.state.catalogued)} · Confirmed strikes: {self.state.confirmed_civs_neutralized}"
        )
        self.detection_bar.setValue(int(self.state.detection_level))
        self.stability_bar.setValue(self.tech.universe_stability)
        self.internal_stability_bar.setValue(self.defenses.internal_stability)
        
        self.stability_bar.setStyleSheet(f"QProgressBar::chunk {{ background-color: {'#C55' if self.tech.universe_stability < 30 else '#5C5'}; }}")
        self.internal_stability_bar.setStyleSheet(f"QProgressBar::chunk {{ background-color: {'#C55' if self.defenses.internal_stability < 50 else '#5C5'}; }}")

        if self.state.current_civ:
            civ = self.state.current_civ
            self.signal_display.setText(self._format_signal_readout(civ))
            self._refresh_scope(civ)

        self.decipher_btn.setVisible(self._can_decipher())
        if not self.decipher_panel.isHidden() and not self._can_decipher():
            self.decipher_panel.hide_panel()
        
        is_event = self.state.active_event is not None
        is_failure = self.state.pending_failure_resolution
        show_weapons = not is_event and not is_failure
        for i in range(self.weapon_buttons_layout.count()):
            self.weapon_buttons_layout.itemAt(i).widget().setVisible(show_weapons)

        if is_failure:
            for btn in self.event_buttons:
                btn.hide()
            self._update_failure_buttons()
        elif is_event:
            self._update_event_buttons()
        else:
            for btn in self.event_buttons:
                btn.hide()
            self._update_weapon_buttons()
            
        self._update_research_ui()
        self._update_internal_security_ui()

        if self.state.pending_failure_resolution:
            self.signal_group.setStyleSheet("QGroupBox { color: #ff8844; font-weight: bold; }")
        elif self.state.hunter_active:
            self.signal_group.setTitle(
                f"HUNTER ANALYSIS ({self.state.hunter_turns_remaining} turns remaining)"
            )
            self.signal_group.setStyleSheet("QGroupBox { color: red; font-weight: bold; }")
        else:
            self.signal_group.setTitle("Signal Analysis")
            self.signal_group.setStyleSheet("")

    def _clear_choice_buttons(self):
        for btn in self.event_buttons:
            btn.deleteLater()
        self.event_buttons.clear()

    def _update_failure_buttons(self):
        self._clear_choice_buttons()
        civ = self.state.current_civ
        collapse_cost, collapse_eff = self._compute_weapon_cost(civ, WeaponType.DIMENSIONAL_COLLAPSE)
        desperate_eff = min(100, collapse_eff + GameConstants.DESPERATION_COLLAPSE_BONUS)

        choices = [
            ("Emergency Dimensional Collapse", "red"),
            ("Wait It Out", "gray"),
        ]
        for text, color in choices:
            btn = QPushButton(text)
            btn.setMinimumHeight(50)
            btn.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
            self._style_colored_button(btn, color)
            if text.startswith("Emergency"):
                tip = (
                    f"Last resort after {self.state.failed_weapon_label} failed.\n"
                    f"Cost: {collapse_cost:.1f} resources · Effectiveness: {desperate_eff}% "
                    f"(includes +{GameConstants.DESPERATION_COLLAPSE_BONUS}% emergency bonus)\n"
                    "Heavy universe stability damage if used."
                )
            else:
                tip = (
                    "Do nothing further this turn. The signal stays unresolved.\n"
                    f"+{GameConstants.FAILURE_WAIT_DETECTION_BONUS} detection · "
                    "latent threats may increase."
                )
            self._set_floating_tooltip(btn, tip)
            btn.clicked.connect(partial(self.handle_failure_choice, text))
            btn.setEnabled(not self.state.game_over)
            if text.startswith("Emergency"):
                btn.setEnabled(self.state.resources >= collapse_cost and not self.state.game_over)
            self.event_buttons_layout.addWidget(btn)
            self.event_buttons.append(btn)
            btn.show()

        if self.state.hunter_active:
            self.signal_group.setTitle("HUNTER — OPERATION FAILED — CHOOSE")
        else:
            self.signal_group.setTitle("Signal Unresolved — Command Decision Required")

    def _update_event_buttons(self):
        self._clear_choice_buttons()

        event = self.state.active_event
        if not event:
            return
        
        choices = []
        if event.event_type == EventType.GHOST_SIGNAL:
            if event.stage == 0:
                choices = [("Investigate", "blue"), ("Ignore", "gray")]
        elif event.event_type == EventType.SPY_PROBE:
            choices = [("Attack", "red"), ("Ignore", "gray"), ("Contact", "cyan")]
        elif event.event_type == EventType.TOMB_WORLD:
            choices = [("Destroy", "red"), ("Ignore", "gray"), ("Investigate", "purple")]

        for text, color in choices:
            btn = QPushButton(text)
            btn.setMinimumHeight(50)
            btn.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
            self._style_colored_button(btn, color)
            self._set_floating_tooltip(btn, self._event_choice_tooltip(event.event_type, text))
            btn.clicked.connect(partial(self.handle_event_choice, text))
            self.event_buttons_layout.addWidget(btn)
            self.event_buttons.append(btn)
            btn.show()

    def _update_weapon_buttons(self):
        if not self.state.current_civ or self.state.active_event: return
        for weapon_type, btn in self.weapon_buttons_map.items():
            btn.setEnabled(not self.state.game_over)
            if weapon_type == WeaponType.NONE:
                self._set_floating_tooltip(btn, Technology.WEAPON_DESCRIPTIONS[WeaponType.NONE])
                continue
            cost, effectiveness = self._compute_weapon_cost(self.state.current_civ, weapon_type)
            btn.setEnabled(self.state.resources >= cost and not self.state.game_over)
            reduction = self.tech.weapon_cost_reduction(weapon_type) * 100
            tip = Technology.WEAPON_DESCRIPTIONS.get(weapon_type, "")
            tip += f"\n\nCost: {cost:.1f} resources"
            if reduction > 0:
                tip += f" ({reduction:.0f}% logistics discount)"
            bonus = self.tech.weapon_effectiveness_bonus(weapon_type)
            tip += f"\nEffectiveness: {effectiveness}%"
            if bonus:
                tip += f" (includes +{bonus}% from upgrades)"
            det_mult = self.tech.weapon_detection_multiplier(weapon_type)
            if det_mult < 1.0 and weapon_type != WeaponType.NONE:
                tip += f"\nDetection on use: ×{det_mult:.2f}"
            self._set_floating_tooltip(btn, tip)

    def _update_research_ui(self):
        self.research_points_label.setText(f"Research Points (RP): {self.research.available_points:.1f}")
        if self.research.current_research:
            c, k, u = self.research.current_research
            progress = self.research.research_progress
            self.current_research_label.setText(f"Researching: {u} ({progress}/{GameConstants.RESEARCH_COMPLETION_TURNS})")
        else:
            self.current_research_label.setText("Idle")
        
        if self.research.research_queue:
            names = ", ".join(u for _, _, u in self.research.research_queue)
            self.research_queue_label.setText(f"Queue: {names}")
        else:
            self.research_queue_label.setText("Queue: —")
        
        for (category, key, upgrade_name), btn in self.research_buttons.items():
            data = Technology.UPGRADE_TREES[category][key][upgrade_name]
            prereq = data["prerequisite"]
            
            is_hidden = data.get("hidden", False)
            if is_hidden:
                btn.setVisible(False)
                continue
            else:
                btn.setVisible(True)

            is_purchased = upgrade_name in self.tech.purchased_upgrades[key]
            prereq_met = prereq in self.tech.purchased_upgrades[key]
            is_unlocked = (category, key, upgrade_name) in self.research.unlocked_for_purchase
            is_being_researched = any(
                (category, key, upgrade_name) == item for item in self.research.research_queue
            ) or (category, key, upgrade_name) == self.research.current_research

            try: btn.clicked.disconnect()
            except TypeError: pass

            if is_purchased:
                btn.setText(f"✓ {upgrade_name}")
                btn.setEnabled(False)
                btn.setStyleSheet("background: #252530; color: #666680; border: 1px solid #3a3a50; border-radius: 4px;")
            elif is_unlocked and prereq_met:
                cost = data['upgrade_cost']
                btn.setText(f"{upgrade_name} · {cost} UP")
                btn.setEnabled(self.state.upgrade_points >= cost)
                btn.clicked.connect(partial(self.purchase_upgrade_action, category, key, upgrade_name))
                btn.setStyleSheet("background: qlineargradient(x1:0,y1:0,x2:0,y2:1,stop:0 #c8971e,stop:0.08 #9a6e10,stop:1 #9a6e10); color: #faf0d0; border: 1px solid rgba(255,220,80,0.25); border-top: 1px solid rgba(255,230,120,0.5); border-radius: 4px; font-weight: bold;")
            elif is_unlocked and not prereq_met:
                btn.setText(f"{upgrade_name} (←{prereq})")
                btn.setEnabled(False)
                btn.setStyleSheet("background: #2e2e3e; color: #7878a0; border: 1px solid #3a3a52; border-radius: 4px;")
            elif is_being_researched:
                btn.setText(f"{upgrade_name} …")
                btn.setEnabled(False)
                btn.setStyleSheet("background: #2e2e3e; color: #9898b8; border: 1px dashed #3a3a52; border-radius: 4px;")
            else:
                cost = data['research_cost']
                btn.setText(f"{upgrade_name} · {cost} RP")
                btn.setEnabled(self.research.available_points >= cost and prereq_met)
                btn.clicked.connect(partial(self.queue_research_action, category, key, upgrade_name))
                btn.setStyleSheet("background: qlineargradient(x1:0,y1:0,x2:0,y2:1,stop:0 #3e3e5e,stop:0.1 #2e2e48,stop:1 #2e2e48); color: #d8d8f0; border: 1px solid rgba(255,255,255,0.08); border-top: 1px solid rgba(255,255,255,0.16); border-radius: 4px;")

            tip = Technology.upgrade_tooltip(category, key, upgrade_name, data)
            if is_purchased:
                tip += "\n\nStatus: Installed"
            elif is_unlocked and prereq_met:
                tip += "\n\nStatus: Ready to purchase"
            elif is_being_researched:
                tip += "\n\nStatus: Research in progress"
            elif not prereq_met:
                tip += "\n\nStatus: Prerequisite not met"
            elif self.research.available_points < data["research_cost"]:
                tip += "\n\nStatus: Insufficient RP"
            else:
                tip += "\n\nStatus: Available to research"
            self._set_floating_tooltip(btn, tip)

    def _update_internal_security_ui(self):
        self.scrambler_level_label.setText(f"Signal Scrambler Level: {self.defenses.scrambler_level} / 3")
        police_status = "Active" if self.defenses.secret_police_active else "Inactive"
        self.secret_police_status_label.setText(f"Secret Police: {police_status}")
        self.retrieval_teams_label.setText(f"Retrieval Teams: {self.defenses.retrieval_teams}")
        self.decoys_label.setText(f"Decoys Available: {self.defenses.decoys}")

        self._set_floating_tooltip(
            self.scramble_btn,
            "Upgrade signal scramblers (75 resources).\n"
            "Each level reduces detection drift from low internal stability.\n"
            f"Current level: {self.defenses.scrambler_level} / 3",
        )
        self.scramble_btn.setEnabled(
            self.defenses.scrambler_level < 3 and self.state.resources >= 75 and not self.state.game_over
        )

        self._set_floating_tooltip(
            self.police_btn,
            "Establish secret police (150 resources).\n"
            "One-time purchase: +20 internal stability and slower loyalty decay.",
        )
        self.police_btn.setEnabled(
            not self.defenses.secret_police_active and self.state.resources >= 150 and not self.state.game_over
        )

        self._set_floating_tooltip(
            self.retrieve_btn,
            "Deploy a salvage team (50 resources).\n"
            "60% chance to recover 20–80 resources from prior operations.",
        )
        self.retrieve_btn.setEnabled(self.state.resources >= 50 and not self.state.game_over)

        if "Advanced Decoys" in self.tech.purchased_upgrades["Core Systems"]:
            if not hasattr(self, 'build_decoy_btn'):
                self.build_decoy_btn = QPushButton("Build Decoy")
                self._style_colored_button(self.build_decoy_btn, "blue")
                self.build_decoy_btn.setMinimumHeight(48)
                self.build_decoy_btn.clicked.connect(self.build_decoy)
                self.actions_layout.addWidget(self.build_decoy_btn)
            self._set_floating_tooltip(
                self.build_decoy_btn,
                "Construct a high-energy decoy (100 resources).\n"
                "Absorbs one Hunter strike before your homeworld is hit.",
            )
            self.build_decoy_btn.setEnabled(self.state.resources >= 100 and not self.state.game_over)
        
        if "Emergency Teleport" in self.tech.purchased_upgrades["Core Systems"] and not self.defenses.teleport_used:
            if not hasattr(self, 'teleport_btn'):
                self.teleport_btn = QPushButton("Emergency Teleport")
                self._style_colored_button(self.teleport_btn, "purple")
                self.teleport_btn.setMinimumHeight(48)
                self.teleport_btn.clicked.connect(self.emergency_teleport)
                self.actions_layout.addWidget(self.teleport_btn)
            self._set_floating_tooltip(
                self.teleport_btn,
                "Emergency displacement (250 resources). One use only.\n"
                "Breaks an active Hunter lock; costs 20 internal stability.",
            )
            self.teleport_btn.setEnabled(self.state.resources >= 250 and not self.state.game_over)
            self.teleport_btn.setVisible(self.state.hunter_active)
        elif hasattr(self, 'teleport_btn'):
            self.teleport_btn.setVisible(False)


    def _refresh_scope(self, civ):
        if civ is None or not hasattr(civ, "signal_type"):
            self.signal_scope.clear()
            return
        fp = signal_fingerprint(civ) if hasattr(civ, "phase") else None
        seed = abs(hash(fp)) if fp else random.randint(0, 99999)
        self.signal_scope.set_animation_enabled(True)
        self.signal_scope.set_signal(
            civ.phase,
            civ.signal_type,
            civ.distance,
            seed=seed,
            alert=getattr(civ, "is_hunter", False),
        )

    def _can_decipher(self) -> bool:
        if self.state.game_over or self.state.pending_failure_resolution:
            return False
        if self.state.active_event is not None:
            return False
        civ = self.state.current_civ
        if not civ or not hasattr(civ, "signal_type"):
            return False
        if getattr(civ, "is_event", False) or getattr(civ, "is_hunter", False):
            return False
        if self.state.decipher_solved or self.state.decipher_attempts_remaining <= 0:
            return False
        return True

    def _decipher_seed(self, civ) -> int:
        fp = signal_fingerprint(civ)
        base = abs(hash(fp)) if fp else random.randint(0, 99999)
        return base + (GameConstants.DECIPHER_ATTEMPTS_PER_SIGNAL - self.state.decipher_attempts_remaining)

    def _open_decipher(self):
        civ = self.state.current_civ
        if not self._can_decipher():
            return
        self.decipher_panel.setup_puzzle(
            civ.signal_type.name,
            self._decipher_seed(civ),
            self.state.decipher_attempts_remaining,
        )
        self.decipher_panel.show()
        self.log_message("<font color='cyan'>Frequency analyzer online. Match peaks to modulation class.</font>")

    def _close_decipher_panel(self):
        self.decipher_panel.hide_panel()

    def _build_decipher_intel(self, civ) -> dict:
        traits = ", ".join(t.value for t in civ.traits) if civ.traits else "none observed"
        return {
            "modulation": civ.signal_type.value,
            "is_civilization": civ.is_civilization,
            "is_threat": civ.is_threat,
            "traits": traits,
            "source": civ.source.value,
        }

    def _format_signal_readout(self, civ) -> str:
        fp = signal_fingerprint(civ) if hasattr(civ, "phase") else None
        catalogued = fp in self.state.catalogued if fp else False
        text = civ.get_signal_description(catalogued, self.state.current_tech_estimate)
        if self.state.decipher_solved and self.state.decipher_reveals:
            r = self.state.decipher_reveals
            civ_color = "lime" if r["is_civilization"] else "#888"
            threat_color = "red" if r["is_threat"] else "#8c8"
            text += (
                "<br><br><font color='#88ffcc'><b>── DECIPHERED INTELLIGENCE ──</b></font><br>"
                f"<b>Verified modulation:</b> {r['modulation']}<br>"
                f"<b>Technosignature:</b> <font color='{civ_color}'>"
                f"{'CONFIRMED — artificial origin' if r['is_civilization'] else 'NOT DETECTED — natural'}</font><br>"
            )
            if r["is_civilization"]:
                text += (
                    f"<b>Threat profile:</b> <font color='{threat_color}'>"
                    f"{'HOSTILE indicators' if r['is_threat'] else 'no hostile indicators'}</font><br>"
                    f"<b>Observed traits:</b> {r['traits']}<br>"
                )
            text += f"<b>Origin verified:</b> {r['source']}"
        return text

    def _on_decipher_guess(self, type_name: str):
        civ = self.state.current_civ
        if not civ or self.state.game_over:
            return

        if self.decipher_panel.check_guess(type_name):
            self.state.decipher_solved = True
            self.state.decipher_reveals = self._build_decipher_intel(civ)
            self.research.available_points += GameConstants.DECIPHER_SUCCESS_RP
            self.log_message(
                f"<font color='lime'><b>Decipher success.</b> Pattern matches "
                f"{civ.signal_type.value}. +{GameConstants.DECIPHER_SUCCESS_RP} RP.</font>"
            )
            if civ.is_civilization:
                self.log_message(
                    "<font color='cyan'>Verified technosignature — artificial origin confirmed.</font>"
                )
            self.decipher_panel.hide_panel()
        else:
            self.state.decipher_attempts_remaining -= 1
            self.state.detection_level = min(
                GameConstants.MAX_DETECTION_LEVEL,
                self.state.detection_level + GameConstants.DECIPHER_FAIL_DETECTION,
            )
            self.log_message(
                f"<font color='red'>Decipher mismatch — spectrogram does not fit that class. "
                f"+{GameConstants.DECIPHER_FAIL_DETECTION} detection.</font>"
            )
            if self.state.decipher_attempts_remaining <= 0:
                self.log_message(
                    "<font color='orange'>Analyzer exhausted on this signature.</font>"
                )
                self.decipher_panel.hide_panel()
            else:
                self.decipher_panel.setup_puzzle(
                    civ.signal_type.name,
                    self._decipher_seed(civ),
                    self.state.decipher_attempts_remaining,
                )
            self._check_game_over()

        self._update_ui()

    def log_message(self, message):
        self.log_display.append(f"<span style='color: #c8c8d4;'>Turn {self.state.turns}:</span> {message}")
        self.log_display.verticalScrollBar().setValue(self.log_display.verticalScrollBar().maximum())

    def disable_buttons(self):
        for btn in self.weapon_buttons_map.values():
            btn.setEnabled(False)
    
    def animate_resource_change(self, amount):
        label = QLabel(f"{'+' if amount > 0 else ''}{amount:.1f}", self)
        label.setFont(QFont("Arial", 12, QFont.Weight.Bold))
        label.setStyleSheet(f"color: {'lime' if amount > 0 else 'red'}; background: transparent;")
        label.move(self.resource_label.pos().x() + 120, self.resource_label.pos().y())
        label.show()
        def update_animation():
            label.move(label.pos().x(), label.pos().y() - 1)
            opacity = label.windowOpacity() - 0.05
            if opacity <= 0: label.deleteLater()
            else:
                label.setWindowOpacity(opacity)
                QTimer.singleShot(50, update_animation)
        QTimer.singleShot(50, update_animation)

    def _compute_weapon_cost(self, civ, weapon_type: WeaponType):
        base_cost, effectiveness = civ.get_weapon_cost(weapon_type)
        if weapon_type == WeaponType.NONE:
            return 0, effectiveness
        reduction = self.tech.weapon_cost_reduction(weapon_type)
        bonus = self.tech.weapon_effectiveness_bonus(weapon_type)
        effectiveness = min(100, effectiveness + bonus)
        return base_cost * (1.0 - reduction), effectiveness

    def _log_weapon_intel(self, civ, weapon_type: WeaponType):
        if weapon_type not in (WeaponType.QUANTUM_SPY, WeaponType.STEALTH_PROBE):
            return
        if getattr(civ, "is_event", False):
            return
        if civ.is_civilization:
            self.log_message(
                "<font color='cyan'><b>Intel confirm:</b> Technosignature verified — artificial origin.</font>"
            )
            if civ.traits:
                traits = ", ".join(t.value for t in civ.traits)
                self.log_message(f"<font color='cyan'>Observed traits: {traits}</font>")
            threat = "HOSTILE indicators" if civ.is_threat else "no hostile indicators"
            self.log_message(f"<font color='cyan'>Threat profile: {threat}</font>")
        else:
            self.log_message(
                "<font color='gray'><b>Intel sweep:</b> No technosignature — likely natural source.</font>"
            )

    def _grant_strike_civ_bonuses(self, weapon_type: WeaponType):
        if weapon_type == WeaponType.RELATIVISTIC_STRIKE:
            res = random.randint(*GameConstants.RELATIVISTIC_CIV_RESOURCE_BONUS)
            up = random.randint(*GameConstants.RELATIVISTIC_CIV_UP_BONUS)
        elif weapon_type == WeaponType.DIMENSIONAL_COLLAPSE:
            res = random.randint(*GameConstants.DIMENSIONAL_CIV_RESOURCE_BONUS)
            up = random.randint(*GameConstants.DIMENSIONAL_CIV_UP_BONUS)
        else:
            return
        self.state.resources += res
        self.state.upgrade_points += up
        self.log_message(
            f"<font color='gold'>Salvage from confirmed civilization: +{res} resources, +{up} UP.</font>"
        )

    def _style_colored_button(self, btn: QPushButton, color_name: str):
        bases = {
            "gray":   ("#52526a", "#3e3e50"),
            "purple": ("#612494", "#4a1a6e"),
            "blue":   ("#1258a0", "#0d3d6e"),
            "orange": ("#a84a00", "#7a3500"),
            "red":    ("#9e1f1f", "#6e1414"),
            "teal":   ("#0e6670", "#0a4a52"),
            "green":  ("#256630", "#1a4a20"),
            "cyan":   ("#0e647a", "#0a4858"),
        }
        hovers = {
            "gray":   "#6a6a88",
            "purple": "#7c30c0",
            "blue":   "#1a6ec0",
            "orange": "#d45f00",
            "red":    "#c42828",
            "teal":   "#148898",
            "green":  "#2e7d35",
            "cyan":   "#1294b8",
        }
        presseds = {
            "gray":   "#2a2a3a",
            "purple": "#360e52",
            "blue":   "#082850",
            "orange": "#582400",
            "red":    "#500e0e",
            "teal":   "#063438",
            "green":  "#102e14",
            "cyan":   "#063040",
        }
        base_light, base_dark = bases.get(color_name, ("#52526a", "#3e3e50"))
        hover = hovers.get(color_name, "#6a6a88")
        pressed = presseds.get(color_name, "#2a2a3a")
        btn.setFont(QFont("Arial", 10, QFont.Weight.Bold))
        btn.setStyleSheet(f"""
            QPushButton {{
                background: qlineargradient(
                    x1:0, y1:0, x2:0, y2:1,
                    stop:0 {base_light},
                    stop:0.08 {base_dark},
                    stop:1 {base_dark}
                );
                color: #eeeef8;
                border: 1px solid rgba(255,255,255,0.10);
                border-top: 1px solid rgba(255,255,255,0.22);
                border-bottom: 1px solid rgba(0,0,0,0.45);
                padding: 8px;
                font-weight: bold;
                border-radius: 5px;
                letter-spacing: 0.5px;
            }}
            QPushButton:hover {{
                background: qlineargradient(
                    x1:0, y1:0, x2:0, y2:1,
                    stop:0 {hover},
                    stop:1 {base_dark}
                );
                border-top: 1px solid rgba(255,255,255,0.35);
                color: #ffffff;
            }}
            QPushButton:pressed {{
                background: {pressed};
                border-top: 1px solid rgba(0,0,0,0.4);
                padding-top: 9px;
                padding-bottom: 7px;
            }}
            QPushButton:disabled {{
                background: #2a2a38;
                color: #666680;
                border: 1px solid #3a3a50;
            }}
        """)

    def _set_floating_tooltip(self, widget, text: str):
        widget.setToolTip(text)
        widget.setToolTipDuration(GameConstants.TOOLTIP_DURATION_MS)

    def _event_choice_tooltip(self, event_type: EventType, choice: str) -> str:
        tips = {
            (EventType.GHOST_SIGNAL, "Investigate"): (
                "Send a probe into empty space.\n"
                "May reveal debris resources and unlock ghost-signal research."
            ),
            (EventType.GHOST_SIGNAL, "Ignore"): "Dismiss the echo as natural noise and continue.",
            (EventType.SPY_PROBE, "Attack"): "Destroy the probe. Increases detection by 15.",
            (EventType.SPY_PROBE, "Ignore"): "Take no action. Small chance the probe exposes your location.",
            (EventType.SPY_PROBE, "Contact"): "Transmit a peaceful message. Rare alternative outcome.",
            (EventType.TOMB_WORLD, "Destroy"): "Collapse the tomb shell. Risk of home-system instability.",
            (EventType.TOMB_WORLD, "Ignore"): "Leave the anomaly undisturbed.",
            (EventType.TOMB_WORLD, "Investigate"): "Retrieve the data core. Alternate ending path.",
        }
        return tips.get((event_type, choice), choice)

    def _lighten_color(self, color_name):
        # Retained for compatibility; gradient buttons handle their own hover stops.
        return {
            "gray": "#6a6a88", "purple": "#7c30c0", "blue": "#1a6ec0",
            "orange": "#d45f00", "red": "#c42828", "teal": "#148898",
            "green": "#2e7d35", "cyan": "#1294b8",
        }.get(color_name, color_name)

if __name__ == "__main__":
    app = QApplication(sys.argv)
    app.setStyle("Fusion")
    game = DarkForestGame()
    game.show()
    logger.info("Application running")
    sys.exit(app.exec())
