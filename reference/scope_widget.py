"""
Oscilloscope-style signal display for The Dark Forest.

Visual language (player-learnable):
  NATURAL       — noisy, irregular trace
  SIMPLE        — clean periodic pulses
  COMPLEX       — beating / modulated carrier
  MATHEMATICAL  — stepped, discrete levels
  BROADCAST     — strong carrier + rhythmic envelope
  REPEATING_ECHO— damped echoes after main burst

Doppler (phase):
  BLUE_SHIFT    — blue wash, trace scrolls toward observer (right), slightly compressed
  RED_SHIFT     — red wash, trace scrolls away (left), stretched
  NEUTRAL       — gray wash, slow drift
  ANOMALOUS     — violet wash, occasional phase glitches
"""
from __future__ import annotations

import math
from PyQt6.QtCore import Qt, QTimer, QRectF, QPointF
from PyQt6.QtGui import QPainter, QPen, QColor, QFont, QLinearGradient, QBrush
from PyQt6.QtWidgets import QWidget, QSizePolicy


class SignalScopeWidget(QWidget):
  """Animated scope: waveform + Doppler tint + range rail."""

  def __init__(self, parent=None):
    super().__init__(parent)
    self._phase = None
    self._signal_type = None
    self._distance = 50
    self._seed = 0
    self._scroll = 0.0
    self._anim_time = 0.0
    self._alert = False
    self._active = False

    self.setMinimumHeight(200)
    self.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Expanding)
    self.setStyleSheet("background-color: #050508; border: 1px solid #3a3a50;")

    self._timer = QTimer(self)
    self._timer.timeout.connect(self._on_tick)
    self._timer.start(33)

  def set_signal(self, phase, signal_type, distance: int, seed: int = 0, alert: bool = False):
    self._phase = phase
    self._signal_type = signal_type
    self._distance = max(0, min(120, int(distance)))
    self._seed = int(seed) & 0xFFFF
    self._alert = alert
    self._active = phase is not None and signal_type is not None
    self._anim_time = 0.0
    self.update()

  def clear(self):
    self._active = False
    self._phase = None
    self._signal_type = None
    self.update()

  def set_animation_enabled(self, enabled: bool):
    if enabled:
      if not self._timer.isActive():
        self._timer.start(33)
    else:
      self._timer.stop()

  def _phase_name(self) -> str:
    return getattr(self._phase, "name", "") if self._phase is not None else ""

  def _type_name(self) -> str:
    return getattr(self._signal_type, "name", "") if self._signal_type is not None else ""

  def _on_tick(self):
    if not self._active:
      return
    self._anim_time += 0.033
    base = 0.018
    phase = self._phase_name()
    if phase == "BLUE_SHIFT":
      base = 0.032
    elif phase == "RED_SHIFT":
      base = -0.028
    elif phase == "ANOMALOUS":
      # Smooth drift — avoid modulo gates on scroll that freeze the trace visually
      base = 0.022 + 0.018 * math.sin(self._anim_time * 3.1 + self._seed * 0.02)
    if self._alert:
      base *= 1.35
    self._scroll += base
    self.update()

  def _noise(self, x: float, t: float) -> float:
    """Deterministic pseudo-noise from seed."""
    n = math.sin(x * 12.9898 + self._seed * 0.13 + t * 3.1) * 43758.5453
    return (n - math.floor(n)) * 2.0 - 1.0

  def _wave_y(self, x_norm: float, t: float) -> float:
    """x_norm in [0,1], returns y offset in [-1, 1]."""
    if self._signal_type is None:
      return 0.0

    x = x_norm * math.tau + t
    st = self._type_name()
    ph = self._phase_name()

    freq = 1.0
    if ph == "BLUE_SHIFT":
      freq = 1.22
    elif ph == "RED_SHIFT":
      freq = 0.78
    elif ph == "ANOMALOUS":
      freq = 1.0 + 0.35 * math.sin(t * 2.7 + self._seed)

    if st == "NATURAL":
      y = 0.35 * math.sin(x * 3.1 * freq + self._seed)
      y += 0.25 * math.sin(x * 7.7 + self._seed * 0.5)
      y += 0.45 * self._noise(x_norm * 80, t)
      return max(-1.0, min(1.0, y))

    if st == "SIMPLE":
      period = 0.14
      p = (x_norm + t * 0.15) % period
      return 0.85 if p < period * 0.45 else -0.85

    if st == "COMPLEX":
      carrier = math.sin(x * 5.5 * freq + self._seed * 0.1)
      mod = 0.55 + 0.45 * math.sin(x * 1.2 + t * 0.8)
      return carrier * mod

    if st == "MATHEMATICAL":
      steps = 8
      idx = int((x_norm + t * 0.08) * steps) % steps
      levels = [0.2, 0.55, -0.3, 0.75, -0.65, 0.4, -0.15, 0.9]
      return levels[(idx + self._seed) % steps]

    if st == "BROADCAST":
      env = 0.35 + 0.65 * abs(math.sin((x_norm + t * 0.12) * math.pi))
      carrier = math.sin(x * 9.0 * freq + self._seed)
      return carrier * env

    if st == "REPEATING_ECHO":
      main = math.sin(x * 4.0 + self._seed) * math.exp(-((x_norm - 0.35) ** 2) * 40)
      echo = 0.0
      for off, amp in ((0.22, 0.5), (0.38, 0.28), (0.52, 0.14)):
        echo += amp * math.sin(x * 4.0 + self._seed) * math.exp(-((x_norm - off) ** 2) * 55)
      return max(-1.0, min(1.0, main + echo))

    return math.sin(x + t)

  def _doppler_theme(self) -> tuple[QColor, QColor, str, str]:
    if self._alert:
      return (
        QColor(255, 70, 70),
        QColor(40, 8, 12),
        "◀◀ HOSTILE TRACK",
        "#ff6666",
      )
    if self._phase is None:
      return QColor(160, 160, 170), QColor(12, 12, 18), "— STANDBY —", "#a0a0aa"

    themes = {
      "BLUE_SHIFT": (
        QColor(80, 160, 255),
        QColor(8, 18, 42),
        "◀◀ BLUE SHIFT · APPROACHING",
        "#55aaff",
      ),
      "RED_SHIFT": (
        QColor(255, 100, 70),
        QColor(42, 12, 8),
        "RED SHIFT · RECEEDING ▶▶",
        "#ff7755",
      ),
      "NEUTRAL": (
        QColor(170, 170, 180),
        QColor(16, 16, 22),
        "— NEUTRAL DOPPLER —",
        "#b0b0bc",
      ),
      "ANOMALOUS": (
        QColor(190, 110, 255),
        QColor(28, 10, 38),
        "▲ ANOMALOUS DOPPLER ▲",
        "#cc88ff",
      ),
    }
    return themes.get(self._phase_name(), themes["NEUTRAL"])

  def _wave_color(self) -> QColor:
    if self._alert:
      return QColor(255, 90, 90)
    if self._signal_type is None:
      return QColor(120, 120, 130)

    colors = {
      "NATURAL": QColor(255, 120, 100),
      "SIMPLE": QColor(100, 230, 130),
      "COMPLEX": QColor(110, 150, 255),
      "MATHEMATICAL": QColor(230, 120, 255),
      "BROADCAST": QColor(255, 230, 90),
      "REPEATING_ECHO": QColor(170, 180, 255),
    }
    return colors.get(self._type_name(), QColor(200, 200, 210))

  def paintEvent(self, _event):
    painter = QPainter(self)
    painter.setRenderHint(QPainter.RenderHint.Antialiasing)

    w, h = self.width(), self.height()
    if w < 10 or h < 10:
      return

    accent, bg_tint, doppler_text, _ = self._doppler_theme()
    wave_top = 28
    wave_bottom = h - 36
    wave_h = max(20, wave_bottom - wave_top)

    grad = QLinearGradient(0, 0, 0, h)
    grad.setColorAt(0, bg_tint)
    grad.setColorAt(1, QColor(5, 5, 8))
    painter.fillRect(0, 0, w, h, QBrush(grad))

    self._draw_grid(painter, w, wave_top, wave_bottom)
    self._draw_doppler_banner(painter, w, accent, doppler_text)

    if not self._active:
      painter.setPen(QColor(100, 100, 110))
      painter.setFont(QFont("Consolas", 11))
      painter.drawText(QRectF(0, wave_top, w, wave_h), Qt.AlignmentFlag.AlignCenter, "Awaiting signal…")
      self._draw_range_rail(painter, w, h, accent)
      return

    self._draw_trace(painter, w, wave_top, wave_h)
    self._draw_range_rail(painter, w, h, accent)

  def _draw_grid(self, painter: QPainter, w: int, top: int, bottom: int):
    pen_minor = QPen(QColor(35, 38, 52))
    pen_minor.setWidth(1)
    painter.setPen(pen_minor)
    mid_y = (top + bottom) // 2
    painter.drawLine(0, mid_y, w, mid_y)
    for gx in range(0, w, 40):
      painter.drawLine(gx, top, gx, bottom)
    for gy in range(top, bottom, 24):
      painter.drawLine(0, gy, w, gy)

  def _draw_doppler_banner(self, painter: QPainter, w: int, accent: QColor, text: str):
    painter.setFont(QFont("Consolas", 9, QFont.Weight.Bold))
    painter.setPen(accent)
    painter.drawText(QRectF(8, 6, w - 16, 20), Qt.AlignmentFlag.AlignCenter, text)

  def _draw_trace(self, painter: QPainter, w: int, top: int, wave_h: int):
    color = self._wave_color()
    pen = QPen(color)
    pen.setWidth(2)
    painter.setPen(pen)

    mid = top + wave_h / 2
    amp = wave_h * 0.38
    t = self._scroll
    step = max(2, w // 400)

    points = []
    for px in range(0, w + 1, step):
      x_norm = px / max(1, w)
      y = self._wave_y(x_norm, t)
      points.append(QPointF(px, mid - y * amp))

    for i in range(len(points) - 1):
      painter.drawLine(points[i], points[i + 1])

    glow = QPen(QColor(color.red(), color.green(), color.blue(), 60))
    glow.setWidth(4)
    painter.setPen(glow)
    for i in range(0, len(points) - 1, 2):
      painter.drawLine(points[i], points[i + 1])

  def _draw_range_rail(self, painter: QPainter, w: int, h: int, accent: QColor):
    rail_y = h - 22
    margin = 24
    rail_w = w - 2 * margin

    painter.setPen(QPen(QColor(60, 62, 78)))
    painter.drawLine(margin, rail_y, margin + rail_w, rail_y)

    pos = margin + (min(100, self._distance) / 100.0) * rail_w
    if self._distance < 30:
      marker = QColor(255, 80, 80)
    elif self._distance < 70:
      marker = QColor(255, 170, 80)
    else:
      marker = QColor(90, 210, 120)

    painter.setPen(QPen(marker, 2))
    painter.setBrush(QBrush(marker))
    painter.drawEllipse(QPointF(pos, rail_y), 5, 5)

    painter.setFont(QFont("Consolas", 8))
    painter.setPen(QColor(160, 162, 175))
    painter.drawText(QRectF(margin, rail_y + 4, 60, 14), Qt.AlignmentFlag.AlignLeft, "NEAR")
    painter.drawText(
      QRectF(margin + rail_w - 60, rail_y + 4, 60, 14),
      Qt.AlignmentFlag.AlignRight,
      "FAR",
    )
    painter.setPen(accent)
    painter.drawText(
      QRectF(margin, rail_y - 16, rail_w, 14),
      Qt.AlignmentFlag.AlignCenter,
      f"~{self._distance} ly",
    )
