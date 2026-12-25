# The Dark Forest

Strategic signal-analysis game based on the Dark Forest theory. Monitor deep-space signals, infer technosignatures from waveforms and Doppler shift, and decide how to act—while managing detection, resources, and research.

## Requirements

- Python 3.10+
- PyQt6

## Setup

```bash
cd "C:\Users\garre\Desktop\Dark Forest"
pip install -r requirements.txt
```

## Run

```bash
python darkforest.py
```

The window opens at **1920×1080** (minimum **1280×720**). All panels—signal analysis, operations, event log, internal security, and research—are visible on one screen without tabs.

### Reading the scope

The animated trace in **Signal Analysis** is the primary read:

| Trace | Modulation family |
|-------|-------------------|
| Jagged noisy line | Natural |
| Square pulses | Simple |
| Beating waves | Complex |
| Flat steps | Mathematical |
| Pulsing carrier | Broadcast |
| Burst + fading echoes | Repeating echo |

**Doppler:** blue wash + `◀◀` = approaching (blue shift); red wash + `▶▶` = receding. The range rail at the bottom shows estimated distance (marker color: red near, green far). The same signature always produces the same trace shape (catalogue training).

### Frequency analyzer (decipher minigame)

Click **Open Frequency Analyzer** under the scope on each new signal (two attempts per signal):

| Peak pattern | Modulation |
|--------------|------------|
| Noisy, uneven bars everywhere | Natural noise |
| Sharp spikes at low & high bands | Simple pulse |
| Wavy medium-high pairs | Complex beat |
| Tall isolated stripes (stepped) | Stepped math |
| Strong center peak with shoulders | Broadcast |
| Tall left, fading right | Echo decay |

**Success:** verified technosignature, traits, and threat data appended to the readout; +1.5 RP.  
**Failure:** +10 detection per wrong guess.

Debug output is written to `dark_forest_debug.log` in this folder.

## Music

Place audio files in `media/` and edit `media/tracks.json` (see `media/CREDITS.md`).

Music by **DSTechnician** on [Pixabay](https://pixabay.com) (DRM-free).

## Start screen & game over

The game opens on a title screen. When a run ends, use **New Mission** to restart or **Main Menu** to return to the title screen.

## Play notes

- **Waveform + Doppler color** are your primary read: pattern type and blue (approaching) / red (receding) / neutral shift.
- Secondary readouts are **estimates** and can be wrong—confirm with probes, strikes, and the event log.
- **Catalogued** signatures were encountered before; protocol expects neutralizing **uncatalogued** technosignatures when you judge them real.
