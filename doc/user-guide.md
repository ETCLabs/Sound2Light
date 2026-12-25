# User guide

Applies to version 0.0.4.0.0.0 from [this repository](../README.md). Older ETCLabs versions behave differently in places, see the [changelog](s2l_changelog.md).

- [How it works](#how-it-works)
- [Main window](#main-window)
- [Settings](#settings)
- [Setting the audio level](#setting-the-audio-level)
- [Triggers](#triggers)
- [Assigning OSC messages](#assigning-osc-messages)
- [BPM](#bpm)
- [Presets](#presets)
- [OSC Monitor](#osc-monitor)
- [Shortcuts and gestures](#shortcuts-and-gestures)

## How it works

Sound2Light analyses the audio input 44 times a second and shows the result as a spectrum. Six **triggers** watch that spectrum:

| Trigger | Watches |
|---|---|
| Bass, LoMid, HiMid, High | The loudest point inside an adjustable frequency band |
| Level | The loudest point in the whole spectrum |
| Silence | The inverse of Level, so it is high when the input is quiet |

When a trigger's level reaches its **threshold**, the trigger switches on and sends its *On* message. When the level falls below the threshold it sends its *Off* message. A trigger can instead send a continuous value that follows the sound.

A separate BPM detector finds the tempo and sends it to console effects.

## Main window

| Area | Contents |
|---|---|
| Top left | BPM display and controls |
| Top centre | Waveform (optional), status line, spectrum with the four bands |
| Top right | Gain, Compressor, Auto Gain, Convert to dB, Low Solo Mode |
| Bottom left | Settings, Presets, OSC Monitor, OSC Output, OSC Input, Hide/Show Details |
| Bottom | One column for each of the six triggers |

Drag the divider to resize the top and bottom halves.

### Status line

Above the spectrum, from left to right: preset name (`*` means unsaved changes), audio input, console address and port, send dot, receive port, receive dot.

| Send dot | Meaning |
|---|---|
| Red | TCP is selected but not connected. The tool retries about every 3 seconds. |
| Grey | Idle |
| Green | A message was just sent |

The receive dot flashes green when a valid message arrives. With UDP the send dot never turns red, because UDP cannot detect whether anything is listening.

### Output and input switches

- **OSC Output** turns console messages on or off. When you switch it off, triggers that are on send their *Off* message first. Status feedback and the **Test** button still send when it is off.
- **OSC Input** decides whether incoming remote-control commands are obeyed. Ignored messages still appear in the OSC Monitor.

## Settings

| Setting | Notes |
|---|---|
| OSC IP Address | Address of the console. If Eos Nomad runs on the same computer, use the address shown in the Nomad network settings. |
| OSC Protocol | `UDP`, `TCP 1.0` (packet-length framing, the default) or `TCP 1.1` (SLIP framing). Must match the console. |
| OSC TCP Port | Shown for TCP. Default 3032. |
| OSC UDP Tx Port | Shown for UDP. The port the console **receives** on. Default 8001. |
| OSC UDP Rx Port | Shown for UDP. The port the console **sends** to. Default 8000. |
| Console Type | `Eos`, `Cobalt 7.2`, `Cobalt 7.3+`, `ColorSource` or `Hog 4`. Decides which message templates you are offered. Messages already assigned are not changed. |
| Input | The audio device to listen to |

Console-side settings are in [Console setup](console-setup.md).

### Using the computer's own sound output (Windows)

To analyse what the computer is playing, enable its *Stereo Mix* recording device, if the sound driver provides one:

1. Right-click the speaker icon in the taskbar and open the recording devices.
2. Right-click an empty part of the list and choose **Show Disabled Devices**.
3. Right-click **Stereo Mix** and enable it.
4. Select it under **Input** in Sound2Light.

## Setting the audio level

- **Auto Gain** (on by default) adjusts the gain so that the loudest recent peak sits at about 90 % of the scale. It works between 0.5x and 5x and holds steady when the input is very quiet, so it does not amplify silence.
- After a loud passage, Auto Gain needs several seconds to raise the gain again.
- **Gain** sets the level by hand. It is available only while Auto Gain is off.
- **Compressor** lifts quiet parts relative to loud ones. 1.0 has no effect. Higher values flatten the difference.
- **Convert to dB** uses a decibel scale covering 60 dB, which makes quiet detail easier to see.

Set these before you adjust thresholds, because they change the level that every trigger sees.

## Triggers

### Controls

| Control | Range | Effect |
|---|---|---|
| Slider | 0–100 % | The threshold. The bar beside it shows the live level. |
| Frequency | 20–22050 Hz | Centre of the band (bands only) |
| Width [Oct.] | 0.3–10 | Width of the band in octaves (bands only) |
| On Delay | 0–20 s | The level must stay above the threshold this long before *On* is sent |
| Off Delay | 0–20 s | The level must stay below the threshold this long before *Off* is sent |
| Decay | Off, or up to 20 s | The longest time the trigger stays on. *Off* is then sent even if the sound continues, and the trigger fires again only after the level has dropped below the threshold and risen again. |
| OSC Message | | What to send. Shows `---` when nothing is assigned. |
| OSC Mute | | Stops this trigger's messages. If the trigger is on, its *Off* message is sent first. Green outline: active. Orange outline: muted. |

The delays and Decay do not affect continuous *Level* messages, which are sent as the sound changes.

### Defaults

| Trigger | Frequency | Width | Threshold | On Delay | Off Delay |
|---|---|---|---|---|---|
| Bass | 80 Hz | 1 oct. | 50 % | 0 s | 0 s |
| LoMid | 400 Hz | 1 oct. | 50 % | 0 s | 0 s |
| HiMid | 1000 Hz | 1 oct. | 50 % | 0 s | 0 s |
| High | 5000 Hz | 1 oct. | 50 % | 0 s | 0 s |
| Level | | | 10 % | 0.5 s | 2 s |
| Silence | | | 90 % | 2.5 s | 1 s |

### Adjusting bands in the spectrum

- Drag the **top edge** of a band to change frequency and threshold together.
- Drag the **body** to change frequency only.
- Hold **Ctrl** (Windows) or **Cmd** (macOS) and drag the body to change the width.
- On a touchscreen, pinch sideways to change the width, or vertically to change the threshold.

### Low Solo Mode

Only one band is active at a time. Priority runs from left to right: Bass, LoMid, HiMid, High. This order is fixed, even if you move a band to another frequency. Level and Silence are not affected.

### Starting points

| Goal | Try |
|---|---|
| Flash on the kick drum | Bass band around 60–80 Hz, a short Decay, *Switch* mode |
| Light follows the vocals | HiMid band, *Level* mode on a submaster |
| Fall back to a static look when music stops | Silence trigger that fires a cue |
| Stop flicker on sustained sound | Raise Off Delay |

## Assigning OSC messages

1. Click the button in the **OSC Message** row.
2. Choose a message type at the top left. The list depends on the Console Type.
3. Fill in the target number and options.
4. Hold **Test**. Pressing sends *On* (or the maximum level). Releasing sends *Off* (or the minimum level).
5. Click **OK**.

If you open the window for another trigger while it is still open, it switches to that trigger. Changes you did not confirm with **OK** are lost.

Messages that do not fit any type of the current console type are shown as **Custom**.

Many types offer two modes:

- **Switch** sends an *On Value* and an *Off Value* as the trigger changes state.
- **Level** sends a continuous value. The threshold acts as full scale: a level at or above it sends the maximum. Lower the threshold to reach full sooner.

Available types:

| Console | Types |
|---|---|
| Eos | Channel, Group, Macro, Submaster, Bump Sub, Cue, Fader |
| Cobalt 7.3+ | Master, Direct Select, GOTO, BeatBoss Tap |
| Cobalt 7.2 | Master |
| ColorSource | Playback, Playback Bump |
| Hog 4 | Fader, Cue List, Scene, Macro |
| All | Custom, Inactive |

### Custom messages

| Field | Format | Example |
|---|---|---|
| On Message | `/path=argument` | `/eos/chan/1=100` |
| Off Message | `/path=argument` | `/eos/chan/1=0` |
| Level Message | `/path=` (the value is added after `=`) | `/eos/sub/1=` |
| Level Min Value | Value sent at silence | `0` |
| Level Max Value | Value sent at the threshold | `1` for an Eos submaster, `100` for a channel |

Separate several arguments with commas. Leave a field empty to send nothing. Exact syntax and typing rules are in the [OSC reference](osc-reference.md#message-syntax).

## BPM

### Three ways to set the tempo

| Method | How | Number colour |
|---|---|---|
| Automatic | Tick **Auto BPM** | Light grey. Dark grey if no tempo has been found for more than 5 seconds. |
| Tap | Click the BPM number, or press **Return**, in time with the music | Orange-red |
| Typed | Click the pencil and enter a value up to 300 | Orange-red |

Tapping or typing turns **Auto BPM** off. To go back to automatic detection, tick **Auto BPM** again.

The tapped tempo is averaged over your last three taps. A pause longer than 2 seconds starts a new measurement.

Automatic detection needs about five seconds of audio before it can give a first result. It sends the tempo repeatedly while it has a confident result. A tapped or typed tempo is sent once each time you change it.

### Range

People and algorithms often disagree on whether a song is, say, 70 or 140 BPM. The range settles it: tempos outside are doubled or halved until they fit.

| Option | Tempo range |
|---|---|
| Auto | 50–299 |
| Low | 50–99 |
| Medium (default) | 75–149 |
| High | 100–199 |
| Ultra | 150–299 |

The range applies to detected and tapped tempos.

### Sending the tempo to the console

1. Click **BPM Target**.
2. Click **Add** for each effect you want to control.
3. Enter the effect number. Each effect can be used once.
4. Choose a **Beat Multiplier** from 1/32 to 32. For example, 2 runs a chase at double speed.
5. Click **OK**.

BPM Target supports Eos and Cobalt. On Cobalt 7.3+ a target can be an effect or a BeatBoss. ColorSource and Hog 4 are not supported.

> **Eos:** the console language must be set to English, because the tempo is entered through a command-line instruction.

> **Cobalt:** when an effect is assigned to a BeatBoss, its rate becomes a multiplier of the BeatBoss tempo. Send the tempo to one or the other, not both.

The button below BPM Target mutes the tempo output.

### Waveform and minimal mode

**Waveform** shows the last five seconds of audio. Colours represent frequency content (red low, green mid, blue high) and white lines mark detected beats and hits. The waveform keeps the analysis running even with Auto BPM off, but the detected tempo is then not sent.

The button with the arrows at the bottom of the BPM area shrinks the window to the BPM controls only. Click it again to restore the window.

## Presets

Open **Presets** at the bottom left.

| Button | Action |
|---|---|
| Preset List | Load a preset by clicking its name, or delete it with the bin icon. The loaded preset is outlined green, or blue if it has unsaved changes. |
| Save | Save to the loaded preset |
| Save As | Save as a new preset (`.s2l`) |
| Load From File | Load a preset from any folder |
| Reset | Restore defaults, except the console type |

**Saved in a preset:** gain, compressor, Auto Gain, dB conversion, Low Solo Mode, console type, all trigger settings and messages, mute states, BPM range, targets, manual tempo, Auto BPM and waveform display.

**Not saved in a preset:** IP address, ports, protocol, audio input, OSC Output, OSC Input, OSC Monitor filters and window size. These belong to the computer and are remembered separately.

The current state is saved when the tool closes and restored the next time it starts, even if you did not save a preset.

Keep presets in the default folder if you want them to appear in the Preset List or be loaded over OSC. Avoid dots and purely numeric names: see [known issues](troubleshooting.md#known-issues).

## OSC Monitor

Lists the last 1000 messages with their times. Tick **Incoming Messages** or **Outgoing Messages** to choose what is recorded. Incoming messages are blue. This is the quickest way to see what the tool is sending, or what a console's remote command looks like when it arrives.

## Shortcuts and gestures

| Input | Action |
|---|---|
| Return | Tap tempo |
| Escape | Turn **Auto BPM** on or off |
| Ctrl/Cmd + drag a band | Change band width |
| Two-finger pinch on a band | Change width or threshold |
