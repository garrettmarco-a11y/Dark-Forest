"""
Background music for The Dark Forest.

Place tracks in the project's media/ folder and configure media/tracks.json,
or name files with 'title' / 'menu' in the filename for the title screen.
All other audio files in media/ are used as gameplay playlist tracks.

Music by DSTechnician (Pixabay) — see media/CREDITS.md
"""
from __future__ import annotations

import json
import logging
import random
from pathlib import Path

from PyQt6.QtCore import QUrl
from PyQt6.QtMultimedia import QAudioOutput, QMediaPlayer

logger = logging.getLogger(__name__)

MEDIA_DIR = Path(__file__).resolve().parent / "media"
TRACKS_CONFIG = MEDIA_DIR / "tracks.json"
AUDIO_EXTENSIONS = {".mp3", ".ogg", ".wav", ".flac", ".m4a"}


class GameAudio:
    def __init__(self, volume: float = 0.55):
        self._volume = volume
        self._title_path: Path | None = None
        self._gameplay_paths: list[Path] = []
        self._current_mode: str | None = None
        self._last_played: Path | None = None
        self._advancing = False

        self._player = QMediaPlayer()
        self._output = QAudioOutput()
        self._output.setVolume(volume)
        self._player.setAudioOutput(self._output)
        self._player.mediaStatusChanged.connect(self._on_media_status)
        self._player.playbackStateChanged.connect(self._on_playback_state)

        self._load_track_list()

    def _load_track_list(self):
        if not MEDIA_DIR.is_dir():
            logger.warning("Media folder not found: %s", MEDIA_DIR)
            return

        title_name = None
        gameplay_names: list[str] = []

        if TRACKS_CONFIG.is_file():
            try:
                data = json.loads(TRACKS_CONFIG.read_text(encoding="utf-8"))
                title_name = data.get("title")
                gameplay_names = list(data.get("gameplay", []))
            except (json.JSONDecodeError, OSError) as exc:
                logger.error("Could not read tracks.json: %s", exc)

        all_files = {
            p.name: p for p in MEDIA_DIR.iterdir()
            if p.is_file() and p.suffix.lower() in AUDIO_EXTENSIONS
        }

        if title_name and title_name in all_files:
            self._title_path = all_files[title_name]
        else:
            for name, path in sorted(all_files.items()):
                low = name.lower()
                if any(k in low for k in ("title", "menu", "start")):
                    self._title_path = path
                    break

        configured = [all_files[n] for n in gameplay_names if n in all_files]
        if configured:
            self._gameplay_paths = configured
        else:
            self._gameplay_paths = [
                p for n, p in sorted(all_files.items())
                if p != self._title_path
            ]

        if not self._title_path and self._gameplay_paths:
            self._title_path = self._gameplay_paths[0]
            self._gameplay_paths = self._gameplay_paths[1:]

        logger.info(
            "Audio: title=%s, gameplay=%s",
            self._title_path.name if self._title_path else None,
            [p.name for p in self._gameplay_paths],
        )

    def _on_media_status(self, status):
        if status == QMediaPlayer.MediaStatus.EndOfMedia:
            self._advance_playlist()

    def _on_playback_state(self, state):
        # Qt6 often transitions to StoppedState at end-of-track; mediaStatus catches it too
        if state == QMediaPlayer.PlaybackState.StoppedState:
            if self._player.mediaStatus() == QMediaPlayer.MediaStatus.EndOfMedia:
                self._advance_playlist()

    def _advance_playlist(self):
        if self._advancing:
            return
        self._advancing = True
        try:
            if self._current_mode == "title" and self._title_path:
                self._play_path(self._title_path)
                self._player.play()
            elif self._current_mode == "gameplay" and self._gameplay_paths:
                self._play_next_gameplay()
        finally:
            self._advancing = False

    def _play_next_gameplay(self):
        if not self._gameplay_paths:
            return
        if len(self._gameplay_paths) == 1:
            path = self._gameplay_paths[0]
        else:
            pool = [p for p in self._gameplay_paths if p != self._last_played]
            path = random.choice(pool or self._gameplay_paths)
        self._last_played = path
        self._play_path(path)
        self._player.play()
        logger.info("Now playing: %s", path.name)

    def _play_path(self, path: Path):
        self._player.setSource(QUrl.fromLocalFile(str(path.resolve())))

    def play_title(self):
        self._current_mode = "title"
        self._last_played = None
        if self._title_path:
            self._play_path(self._title_path)
            self._player.play()
        else:
            logger.warning("No title track configured.")

    def play_gameplay(self):
        self._current_mode = "gameplay"
        if self._gameplay_paths:
            self._play_next_gameplay()
        elif self._title_path:
            self._play_path(self._title_path)
            self._player.play()

    def stop(self):
        self._player.stop()

    def set_volume(self, volume: float):
        self._volume = max(0.0, min(1.0, volume))
        self._output.setVolume(self._volume)

    @property
    def volume(self) -> float:
        return self._volume
