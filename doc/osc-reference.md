# OSC reference

- [Remote control commands](#remote-control-commands)
- [Feedback messages](#feedback-messages)
- [Console message templates](#console-message-templates)
- [Message syntax](#message-syntax)
- [Transport details](#transport-details)

Based on the source code. Commands and feedback marked † were also checked against a running build. This page corrects several entries in the 2017 PDF manual.

## Remote control commands

**OSC Input** must be ticked in the main window. The notation `/path=1` means "address `/path` with the argument 1".

### Output and presets

| Command | Effect |
|---|---|
| `/s2l/enabled=1` or `=0` † | Turn OSC Output on or off |
| `/s2l/enabled/toggle` | Toggle OSC Output |
| `/s2l/preset=<name>` † | Load a preset from the preset folder. No path or `.s2l`. The argument must be a **string**. |
| `/s2l/level_feedback=1` or `=0` † | Start or stop level feedback |
| `/s2l/level_feedback/toggle` | Toggle level feedback |

### BPM

| Command | Effect |
|---|---|
| `/s2l/bpm/enabled=1` or `=0` † | Start or stop BPM **analysis**. This does not switch Auto BPM on, see below. |
| `/s2l/bpm/enabled/toggle` † | Toggle BPM analysis |
| `/s2l/bpm/range=<n>` † | Lower limit of the range: `0` (Auto), `50`, `75`, `100` or `150`. Other values are rounded to one of these. |
| `/s2l/bpm/tap` † | Tap the tempo. Turns Auto BPM off. Ignored if the argument is 0. |
| `/s2l/bpm/mute` † | **Toggle** the tempo output mute |

> **Auto BPM cannot be switched on by a direct command.** Since version 0.0.3.1.0.2 a detected tempo is sent to the console only while Auto BPM is ticked, and `/s2l/bpm/enabled=1` starts only the analysis. As a workaround, load a preset that was saved with Auto BPM on.

### Mutes

| Command | Trigger |
|---|---|
| `/s2l/bass/mute` † | Bass |
| `/s2l/lo_mid/mute` | LoMid |
| `/s2l/hi_mid/mute` | HiMid |
| `/s2l/high/mute` | High |
| `/s2l/level/mute` | Level |
| `/s2l/silence/mute` | Silence |

> **Mute commands always toggle.** The PDF manual says `=1` mutes and `=0` unmutes, but the argument is ignored: every message flips the state. Send the command once per change, and use a button that sends nothing on release. Otherwise press and release cancel each other out. Use the mute feedback to see the actual state.

### What counts as "on"

For the `enabled`, `level_feedback` and `toggle` commands:

| Argument | Treated as |
|---|---|
| None | On |
| Integer `1` | On |
| Float above 0.99 | On |
| OSC True | On |
| Anything else, including the **string** `"1"` | Off |

Toggle commands act only on an "on" value, so a button that sends 1 on press and 0 on release toggles once.

Only the start of the address is compared, so longer addresses with the same beginning also match.

## Feedback messages

Sent to the console address, even when OSC Output is off.

### Status

| Message | Argument | Sent when |
|---|---|---|
| `/s2l/out/enabled` † | Integer 0/1 | Output is switched, or on connection |
| `/s2l/out/active_preset` † | String, empty if none | A preset is loaded, or on connection |
| `/s2l/out/error` † | String. `-` means no error. | A preset is loaded or not found |
| `/s2l/out/level_feedback` † | Integer 0/1 | Level feedback is switched |
| `/s2l/out/bpm` † | Integer | A tempo is sent. Not sent while the tempo is muted. |
| `/s2l/out/bpm/enabled` † | String `"0"`/`"1"` | Analysis starts or stops, or on connection |
| `/s2l/out/bpm/range` † | String | The range changes, or on connection |
| `/s2l/out/bpm/mute` † | String `"0"`/`"1"` | The tempo mute changes, or a preset is loaded |
| `/s2l/out/<trigger>/mute` † | String `"0"`/`"1"` | A trigger mute is toggled. Not sent when a preset is loaded. |

In mute feedback, `<trigger>` is one of `bass`, `loMid`, `hiMid`, `high`, `envelope` (the Level trigger) or `silence`. **These names differ from the command names**: for example, you send `/s2l/lo_mid/mute` and receive `/s2l/out/loMid/mute`.

"On connection" means when a TCP connection is made or the protocol setting is changed.

`/s2l/out/bpm/range` can report the number you sent instead of the rounded one in use. Send one of the five listed values to avoid this.

### Level feedback †

Sent 15 times a second after `/s2l/level_feedback=1`. Off each time the tool starts. All values are floats from 0 to 1.

`/s2l/out/bass`, `/s2l/out/lo_mid`, `/s2l/out/hi_mid`, `/s2l/out/high`, `/s2l/out/level`, `/s2l/out/silence`

## Console message templates

What each message type in the OSC Message dialog sends. `N` is the number you enter and `v` is the value.

### Eos

| Type | On / Off | Level | Value range |
|---|---|---|---|
| Channel | `/eos/user/0/chan/N=v` | Same | 0–100 |
| Group | `/eos/user/0/group/N=v` | Same | 0–100 |
| Macro | `/eos/user/0/macro/fire=N` | – | |
| Submaster | `/eos/user/0/sub/N=v` | Same | 0–1 |
| Bump Sub | `/eos/user/0/sub/N/fire=1.0` / `=0.0` | – | |
| Cue | `/eos/user/0/cue/LIST/CUE/fire` | – | |
| Fader | `/eos/user/0/fader/BANK/N=v` | Same | 0–1 |

Macro and Cue can have different targets for On and Off, and either can be left out. The tool stores the user number as `<USER>` and replaces it with `0` when sending.

### Cobalt 7.3+

| Type | On / Off | Level | Value range |
|---|---|---|---|
| Master | `/cobalt/playback/N/level=v` | Same | 0–1 |
| Direct Select | `/cobalt/directselect=PAGE,BLOCK,ITEM` (On only) | – | |
| GOTO | `/cobalt/playback/goto/STEP` | – | |
| BeatBoss Tap | `/cobalt/beatboss/N/tap` (On only) | – | |

### Cobalt 7.2

| Type | On / Off | Level | Value range |
|---|---|---|---|
| Master | `/masters/fader/N=v` | Same | 0–1 |

### ColorSource

| Type | On / Off | Level | Value range |
|---|---|---|---|
| Playback | `/cs/playback/N/level=v` | Same | 0–1 |
| Playback Bump | `/cs/playback/N/fire=1` / `=0` | – | |

### Hog 4

| Type | On | Off | Level |
|---|---|---|---|
| Fader | `/hog/hardware/fader/N=v` | Same | Same, 0–255 |
| Cue List | `/hog/playback/go=0,N` | `/hog/playback/release=0,N` (optional) | – |
| Scene | `/hog/playback/go=1,N` | `/hog/playback/release=1,N` (optional) | – |
| Macro | `/hog/playback/go=2,N` | `/hog/playback/release=2,N` (optional) | – |

### Tempo targets

| Console | Target | Message |
|---|---|---|
| Eos | Effect | `/eos/user/0/newcmd/Effect/N/BPM/<BPM1>/#` |
| Cobalt 7.2 and 7.3+ | Effect | `/effects/bpm/N=<BPM1>` |
| Cobalt 7.3+ | BeatBoss | `/cobalt/beatboss/N/bpm/<BPM1>` |

The placeholder is replaced by the tempo, rounded to a whole number and with a leading zero: 120 BPM is sent as `0120`. The zero stops Eos from misreading single-digit values. Other multipliers use `<BPM2>`, `<BPM4>`, `<BPM8>`, `<BPM16>`, `<BPM32>`, and `<BPM1-2>`, `<BPM1-4>`, `<BPM1-8>`, `<BPM1-16>`, `<BPM1-32>` for fractions.

## Message syntax

Applies to custom messages and to the messages stored in presets.

```
/path/to/target=argument1,argument2
```

- The message must start with `/`.
- Arguments follow the **last** `=`, separated by commas. Without `=`, no argument is sent.
- Types are chosen automatically: `5` is a 32-bit integer, `5.0` is a 32-bit float, anything else is a string.
- `<USER>` is replaced by `0`.
- Use Latin-1 characters only.

A **Level Message** must end with `=`. The value is added with three decimals and always sent as a float. A new value is sent only when the level changes by more than 0.1 % of full scale, up to 44 times a second.

The scaling is `min + limit(level / threshold, 0, 1) × (max − min)`, so a threshold of 0 sends nothing.

## Transport details

| | |
|---|---|
| TCP role | Client. Retries 3 seconds after an error. |
| TCP 1.0 framing † | 4-byte big-endian length before each packet |
| TCP 1.1 framing † | SLIP, with an END byte before and after each packet |
| UDP | Sends to the configured address and Tx port, listens on the Rx port |
| Bundles | Accepted on input. Time tags are ignored and messages run at once. |
| Input size limit | With TCP 1.0, messages longer than 512 bytes are discarded. The same applies inside bundles on any protocol. |
| Accepted argument types | Integer, float, string, True, False |
