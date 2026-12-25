# Architecture

Sound2Light is a Qt 5 application. The processing is in C++ and the interface in QML. All of it is in `src/`.

## Signal chain

**Audio input** (whenever the device has data)

```
QAudioInputWrapper → MonoAudioBuffer
```

**Triggers** (44 times a second)

```
MonoAudioBuffer → FFTAnalyzer → ScaledSpectrum → TriggerGenerator → TriggerFilter → OSCNetworkManager
```

**Tempo** (20 times a second, tempo calculated on every fifth call)

```
MonoAudioBuffer → BPMDetector → BPMOscControler → OSCNetworkManager
```

**Remote control** (when a message arrives)

```
OSCNetworkManager → OSCMessage → OSCMapping → MainController
```

Everything is driven by timers and signals in the Qt event loop, with no worker threads in the project's own code. Slow work in any step therefore delays the interface and the output.

## Classes

| Class | Role |
|---|---|
| `MainController` | Creates and connects everything, handles presets and settings, and is the `controller` object in QML |
| `AudioInputInterface`, `QAudioInputWrapper` | Audio device access, and its Qt Multimedia implementation |
| `MonoAudioBuffer` | Mixes the input to mono and keeps the last 16384 samples |
| `FFTAnalyzer` | 4096-sample FFT with a Hann window. Calls the triggers and applies Low Solo Mode. |
| `BasicFFTInterface`, `FFTRealWrapper` | FFT interface, and its FFTReal implementation |
| `ScaledSpectrum` | Turns the FFT result into 200 logarithmic steps from 20 Hz to 22.05 kHz. Applies gain, compression, dB conversion and Auto Gain. |
| `TriggerGenerator` | Compares a level with the threshold and sends continuous level messages |
| `TriggerFilter` | Applies On Delay, Off Delay and Decay, and sends On and Off messages |
| `TriggerOscParameters` | Stores one trigger's messages |
| `TriggerGuiController` | Exposes one trigger to QML |
| `BPMDetector` | Finds the tempo |
| `BPMTapDetector` | Tapped and typed tempo |
| `BPMOscControler` | Fills in the tempo placeholders and sends the messages |
| `OSCNetworkManager` | UDP and TCP sockets, framing, reconnecting, message log |
| `OSCParser` | ETC's low-level OSC packet reader and writer |
| `OSCMessage` | A received message as Qt types |
| `OSCMapping` | Maps `/s2l/...` commands to actions and sends feedback |

## How key parts work

### Trigger timing

`TriggerGenerator` reports when the level crosses the threshold. `TriggerFilter` turns that into messages with three single-shot timers:

- Rising: start the On Delay timer. When it ends, send *On* and start the Decay timer if one is set.
- Falling: cancel a pending *On*. If the output is on, start the Off Delay timer. When it ends, send *Off*.
- Decay ends: send *Off*, whatever the level.

Level messages do not pass through `TriggerFilter`, so delays do not affect them. Each class has its own mute flag, so set both whenever the mute state changes, as `TriggerGenerator::setMute()` does.

`TriggerFilter` remembers the *Off* message that belongs to the last *On* message. `releaseOutput()` sends it when the trigger is muted or OSC Output is switched off, so nothing stays on at the console, even if a preset has replaced the messages in the meantime.

### Low Solo Mode

`FFTAnalyzer::calculateFFT()` goes through the triggers in the order they were added in `MainController::initializeGenerators()`. Once a band is active, the following bands are forced off. The order in that list is therefore the priority.

### Tempo detection

A comment at the top of `BPMDetector.cpp` explains the method in full. In short:

1. Measure how much the spectrum rises between overlapping 2048-sample windows, 256 samples apart. Keep five seconds of these values.
2. Pick out peaks as onsets.
3. Look for evenly spaced series of onsets, allowing for a missing one.
4. Take the strongest series, compare it with recent results, and accept it only when more than 75 % of the recent values agree.

A tempo is sent only if `m_transmitBpm` is set, which is the **Auto BPM** tick box. `MainController::setAutoBpm()` sets it. `m_bpmActive` is separate: it runs the analysis, which is needed by Auto BPM and by the waveform display.

### Settings

`QSettings` in INI format stores both the application settings and presets. `savePresetIndependentSettings()` handles the settings for the computer, and `savePresetAs()` and `loadPreset()` handle presets. The keys are listed in [Files and preset format](file-formats.md).

## Interface

`qml/main.qml` has two halves:

- `SpectrumWithControls.qml`: `BPMSettings`, `WavePlot`, `SpectrumPlot` with a `BandpassPreviewInSpectrum` for each band, and the gain controls
- `TriggerSettingsArea.qml`: `TriggerSettingsLegend` and six `TriggerSettings` columns

Dialogs are loaded by `MainController::openDialog()`, which shows an error message if a file or QML module is missing. On macOS, dialogs with drop-down lists must not be modal, because native menus are disabled while a modal window is open. Reusable controls are in `qml/style/`. QML reaches the C++ side through the global objects `controller`, `bassController`, `loMidController`, `hiMidController`, `highController`, `envelopeController` and `silenceController`.

## Extending the tool

### Add a console type

1. Create `qml/OscMessages<Name>Area.qml`. The simplest starting point is a copy of `OscMessagesColorSourceArea.qml`.
2. In each message type, implement `getMessages()`, which returns `on`, `off`, `level`, `levelMin`, `levelMax` and `shortText`, and `restoreFromMessages()`, which fills the fields from stored messages.
3. Add the file to `qml.qrc`.
4. Add the name to `consoleTypes` in `SettingsDialog.qml`.
5. Add a case to `updateConsoleType()` in `OscMessageDialog.qml`.
6. For tempo support, create a matching `BPMOscMessages<Name>Area.qml` and add it to `qml.qrc` and `BPMOscMessageDialog.qml`. Otherwise the "Unsupported Console" page is shown.

### Add a remote command

1. Add a branch to `OSCMapping::handleMessage()`. Matching is by the **start** of the address, so put longer addresses before shorter ones: `/s2l/enabled/toggle` comes before `/s2l/enabled`.
2. Use `msg.isTrue()` for on/off values.
3. Send feedback under `/s2l/out/` with `forced` set to `true`, so it is sent even when OSC Output is off.
4. If the state should be reported on connection, add it to `sendCurrentState()`.
5. Document it in the [OSC reference](osc-reference.md).

### Add a preset value

Add it to both `savePresetAs()` and `loadPreset()`, with a default for older presets, and to `resetPreset()`. Emit the matching `...Changed` signal so the interface updates.
