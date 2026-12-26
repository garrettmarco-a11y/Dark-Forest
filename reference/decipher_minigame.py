"""
Frequency-analysis decipher minigame for The Dark Forest.

Each modulation family produces a distinct peak pattern across ten bands.
Players match the spectrogram to a modulation class; success reveals ground-truth intel.
"""
from __future__ import annotations

import random
from typing import Callable

from PyQt6.QtCore import Qt, pyqtSignal
from PyQt6.QtGui import QFont, QColor, QPainter, QPen, QBrush
from PyQt6.QtWidgets import (
    QWidget, QVBoxLayout, QHBoxLayout, QLabel, QPushButton,
    QGridLayout, QSizePolicy,
)

# Band indices 0-9 (low → high frequency)
_PROFILES: dict[str, list[int]] = {
    "NATURAL": [45, 62, 38, 71, 55, 48, 66, 42, 58, 50],
    "SIMPLE": [88, 18, 22, 20, 85, 15, 18, 22, 82, 20],
    "COMPLEX": [35, 72, 40, 68, 45, 70, 38, 65, 42, 36],
    "MATHEMATICAL": [15, 78, 12, 80, 14, 82, 16, 79, 13, 18],
    "BROADCAST": [28, 38, 55, 62, 92, 60, 54, 40, 30, 25],
    "REPEATING_ECHO": [90, 48, 28, 18, 12, 8, 6, 5, 5, 5],
}

_GUESS_OPTIONS: list[tuple[str, str]] = [
    ("NATURAL", "Natural noise"),
    ("SIMPLE", "Simple pulse"),
    ("COMPLEX", "Complex beat"),
    ("MATHEMATICAL", "Stepped math"),
    ("BROADCAST", "Broadcast"),
    ("REPEATING_ECHO", "Echo decay"),
]

_COLORS: dict[str, str] = {
    "NATURAL": "#ff7868",
    "SIMPLE": "#66e686",
    "COMPLEX": "#6e96ff",
    "MATHEMATICAL": "#e878ff",
    "BROADCAST": "#ffe65a",
    "REPEATING_ECHO": "#aab4ff",
}


def generate_spectrum(type_name: str, seed: int) -> list[float]:
    """Return normalized band energies [0,1] with light noise."""
    base = _PROFILES.get(type_name, _PROFILES["NATURAL"])
    rng = random.Random(seed & 0xFFFFFFFF)
    raw = [max(5, min(100, v + rng.randint(-12, 12))) for v in base]
    peak = max(raw) or 1
    return [v / peak for v in raw]


class SpectrumDisplay(QWidget):
    """Ten-band spectrogram strip."""

    def __init__(self, parent=None):
        super().__init__(parent)
        self._bands: list[float] = [0.2] * 10
        self.setMinimumHeight(110)
        self.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)

    def set_bands(self, bands: list[float]):
        self._bands = bands[:10] if len(bands) >= 10 else bands + [0.1] * (10 - len(bands))
        self.update()

    def paintEvent(self, _event):
        painter = QPainter(self)
        painter.setRenderHint(QPainter.RenderHint.Antialiasing)
        w, h = self.width(), self.height()
        painter.fillRect(0, 0, w, h, QColor(8, 8, 14))

        margin = 12
        gap = 6
        bar_w = max(8, (w - 2 * margin - 9 * gap) // 10)
        baseline = h - 22

        painter.setPen(QPen(QColor(60, 62, 80)))
        painter.drawLine(margin, baseline, w - margin, baseline)

        for i, level in enumerate(self._bands):
            x = margin + i * (bar_w + gap)
            bar_h = int((h - 36) * max(0.08, min(1.0, level)))
            color = QColor(100, 180, 255)
            if level > 0.75:
                color = QColor(255, 220, 120)
            elif level > 0.5:
                color = QColor(140, 200, 255)
            painter.fillRect(x, baseline - bar_h, bar_w, bar_h, QBrush(color))

        painter.setFont(QFont("Consolas", 8))
        painter.setPen(QColor(120, 122, 140))
        painter.drawText(margin, h - 6, "low Hz")
        painter.drawText(w - margin - 40, h - 6, "high Hz")


class DecipherPanel(QWidget):
    """Inline frequency puzzle; emits guess with SignalType enum name on submit."""

    guess_submitted = pyqtSignal(str)
    panel_closed = pyqtSignal()

    def __init__(self, parent=None):
        super().__init__(parent)
        self._correct_type_name = "NATURAL"
        self._attempts_left = 2
        self._style_button: Callable[[QPushButton, str], None] | None = None

        layout = QVBoxLayout(self)
        layout.setSpacing(8)

        self.title_label = QLabel("Frequency Analysis — match the peak pattern")
        self.title_label.setFont(QFont("Arial", 10, QFont.Weight.Bold))
        self.title_label.setStyleSheet("color: #d0d0e0;")

        self.attempts_label = QLabel()
        self.attempts_label.setStyleSheet("color: #a8a8bc;")

        self.spectrum = SpectrumDisplay()
        layout.addWidget(self.title_label)
        layout.addWidget(self.attempts_label)
        layout.addWidget(self.spectrum)

        self.guess_grid = QGridLayout()
        self.guess_grid.setSpacing(6)
        self._guess_buttons: list[QPushButton] = []
        for idx, (type_name, label) in enumerate(_GUESS_OPTIONS):
            btn = QPushButton(label)
            btn.setMinimumHeight(34)
            btn.setFont(QFont("Arial", 9, QFont.Weight.Bold))
            color = _COLORS.get(type_name, "gray")
            # Darken the accent colour for the body; show a lighter tint on hover.
            btn.setStyleSheet(f"""
                QPushButton {{
                    background: qlineargradient(
                        x1:0, y1:0, x2:0, y2:1,
                        stop:0 {color}, stop:0.1 {color}cc, stop:1 {color}99
                    );
                    color: #111111;
                    border: 1px solid rgba(0,0,0,0.30);
                    border-top: 1px solid rgba(255,255,255,0.30);
                    border-bottom: 1px solid rgba(0,0,0,0.50);
                    border-radius: 4px;
                    padding: 4px;
                    font-weight: bold;
                }}
                QPushButton:hover {{
                    background: qlineargradient(
                        x1:0, y1:0, x2:0, y2:1,
                        stop:0 {color}ff, stop:1 {color}bb
                    );
                    border-top: 1px solid rgba(255,255,255,0.50);
                    color: #000000;
                }}
                QPushButton:pressed {{
                    background: {color}66;
                    border-top: 1px solid rgba(0,0,0,0.30);
                    padding-top: 5px;
                    padding-bottom: 3px;
                }}
                QPushButton:disabled {{
                    background: #2a2a38;
                    color: #666680;
                    border: 1px solid #3a3a50;
                }}
            """)
            btn.clicked.connect(lambda _, n=type_name: self.guess_submitted.emit(n))
            self._guess_buttons.append(btn)
            self.guess_grid.addWidget(btn, idx // 3, idx % 3)
        layout.addLayout(self.guess_grid)

        close_row = QHBoxLayout()
        self.close_btn = QPushButton("Close Analyzer")
        self.close_btn.setMinimumHeight(40)
        self.close_btn.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
        self.close_btn.clicked.connect(self._close)
        close_row.addWidget(self.close_btn)
        layout.addLayout(close_row)

    def setup_puzzle(self, correct_type_name: str, seed: int, attempts_left: int):
        self._correct_type_name = correct_type_name
        self._attempts_left = attempts_left
        bands = generate_spectrum(correct_type_name, seed)
        self.spectrum.set_bands(bands)
        self.attempts_label.setText(
            f"Attempts remaining: {attempts_left} · "
            "Wrong match raises detection"
        )
        self.setEnabled(attempts_left > 0)

    def check_guess(self, type_name: str) -> bool:
        return type_name == self._correct_type_name

    def _close(self):
        self.panel_closed.emit()

    def hide_panel(self):
        self.hide()
