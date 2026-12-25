# Troubleshooting and known issues

- [Troubleshooting](#troubleshooting)
- [Known issues](#known-issues)

ETC Support cannot help with this tool. Search or report problems in the [GitHub issues](https://github.com/ETCLabs/Sound2Light/issues).

## Troubleshooting

### Nothing reaches the console

| Check | Fix |
|---|---|
| The send dot is red | TCP is not connected. Check the IP address, port 3032 for Eos, the network cable and any firewall. |
| The dot flashes green but the console does nothing | Check that the framing matches (TCP 1.0 or 1.1), that OSC receive is enabled on the console, and that the Console Type is right |
| UDP is selected | The dot cannot show a failed connection. Check that Tx equals the console's receive port. |
| **Test** works but triggers do not | Tick **OSC Output**. Check that the trigger is not muted, and see the [mute bug](#mute-states-from-presets-are-not-fully-applied). |
| Eos Nomad is on the same computer | Use the address shown in Nomad's network settings, not `127.0.0.1` |

### No spectrum, or it does not move

- Open Settings and choose the right **Input**.
- Check the input level and mute in the operating system.
- Allow microphone access for the app in the Windows or macOS privacy settings.
- Audio devices are listed when Settings opens. Reopen it after connecting a device.

### A trigger never fires, or never releases

- Compare the live level bar with the slider position and move the slider.
- Check **On Delay**. Sounds shorter than the delay are ignored.
- With **Low Solo Mode** on, a lower band may be holding it back.
- If a trigger fires once and then stops, look at **Decay**. The level must drop below the threshold before it can fire again.

### The tempo is wrong or missing

- Half or double the expected value: choose a different **BPM Range**.
- Dark grey number: no clear beat was found for more than 5 seconds. Tap or type the tempo.
- The tempo is shown but the console does not follow: tick **Auto BPM**, check that **BPM Target** has an entry, and check the tempo mute. On Eos, the console language must be English.

### Remote commands are ignored

- Tick **OSC Input**.
- Look for an `[In]` line in the OSC Monitor. If there is none, check the ports and the console's transmit settings.
- `[Invalid]` or "Check Protocol Settings" means the TCP framing does not match.
- `/s2l/enabled` with a *string* `"1"` turns the output **off**. Send a number.

## Known issues

Found by reviewing and running the current source. "Confirmed" means reproduced with a running build. "From code" means read in the source but not reproduced.

### Mute states from presets are not fully applied

*Confirmed for a muted preset. The other cases are from code.*

Loading a preset updates the mute button and stops *Level* messages, but it does not update the part that sends *On* and *Off* messages. As a result:

- A preset saved with a trigger muted **still sends On and Off messages** after loading.
- If a trigger was muted by hand and you load a preset where it is not muted, On and Off messages **stay silent**, although the button shows it as active.
- **Reset** has the same effect, and the mute button is not refreshed.

This also applies when the tool restores its last state at startup.

**Workaround:** click the affected mute button twice.

**Cause:** `TriggerGenerator::restore()` and `resetParameters()` set `m_mute` without calling `m_filter.setMute()`.

### Remote mute commands ignore their argument

*Confirmed.* `/s2l/<trigger>/mute` and `/s2l/bpm/mute` always toggle, whatever value is sent. See [Mutes](osc-reference.md#mutes).

### Auto BPM has no remote command

*From code.* `/s2l/bpm/enabled=1` starts the analysis but the detected tempo is not sent. The Escape key has the same limit. **Workaround:** load a preset saved with Auto BPM on.

### Loading a preset sends its stored tempo

*Confirmed.* The manual tempo stored in a preset is sent to all tempo targets as soon as the preset loads. From code, this also happens when the preset uses Auto BPM.

### Reset leaves some settings unchanged

*From code.* Reset does not change Auto BPM, the tempo mute, the manual tempo or the console type.

### Preset names

- *Confirmed:* a preset name sent as a number is ignored. Some senders turn `123` into a number, so avoid purely numeric names.
- *From code:* the displayed name ends at the first dot. `Act 1.5.s2l` appears as `Act 1`.

### Receive port display

*From code.* With UDP, the "Rx" number above the spectrum shows the **transmit** port. The setting itself works. Check the real value in Settings.

### Audio format assumptions

*From code.* The tool asks for 44.1 kHz, 16-bit audio and accepts the nearest format if the device cannot provide it, but the analysis still assumes 44.1 kHz and 16 bits. At 48 kHz, frequencies and tempo read about 8 % low. A device that delivers another sample size gives wrong results. **Workaround:** set the device to 44.1 kHz, 16-bit in the operating system.

### Version 0.0.3.1.0.2 only

These are fixed in the source but not in that tagged version: Hog 4 fader values stop at 100 instead of 255, and the Preset List can open behind the main window. See the [changelog](s2l_changelog.md#unreleased-changes-on-master).
