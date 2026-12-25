# Troubleshooting and known issues

- [Troubleshooting](#troubleshooting)
- [Known issues](#known-issues)

This page is for the version in this repository. ETC and ETCLabs do not support it, so please report problems in [this repository](https://github.com/MTLightingDev/Sound2Light/issues).

## Troubleshooting

### Nothing reaches the console

| Check | Fix |
|---|---|
| The send dot is red | TCP is not connected. Check the IP address, port 3032 for Eos, the network cable and any firewall. |
| The dot flashes green but the console does nothing | Check that the framing matches (TCP 1.0 or 1.1), that OSC receive is enabled on the console, and that the Console Type is right |
| macOS asks about, or has blocked, the local network | Allow Sound2Light in *System Settings > Privacy & Security > Local Network* |
| UDP is selected | The dot cannot show a failed connection. Check that Tx equals the console's receive port. |
| **Test** works but triggers do not | Tick **OSC Output**. Check that the trigger is not muted. |
| Eos Nomad is on the same computer | Use the address shown in Nomad's network settings, not `127.0.0.1` |

### No spectrum, or it does not move

- Open Settings and choose the right **Input**.
- Check the input level and mute in the operating system.
- Allow microphone access for the app in the Windows or macOS privacy settings. On macOS, restart the tool afterwards.
- Audio devices are listed when Settings opens. Reopen it after connecting a device.

### A trigger never fires, or never releases

- Compare the live level bar with the slider position and move the slider.
- Check **On Delay**. Sounds shorter than the delay are ignored.
- With **Low Solo Mode** on, a lower band may be holding it back.
- After a loud sound, **Auto Gain** needs several seconds to raise the gain again. Quieter sounds may not trigger until then.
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

These apply to version 0.0.4.0.0.0. Problems fixed since the last ETCLabs release are listed in the [changelog](s2l_changelog.md).

### Remote mute commands only toggle

`/s2l/<trigger>/mute` and `/s2l/bpm/mute` flip the state. There is no command to set a mute directly to on or off. See [Mutes](osc-reference.md#mutes).

### Preset names

- A preset name sent as a number over OSC is ignored. Some senders turn `123` into a number, so avoid purely numeric names.
- The displayed name ends at the first dot. `Act 1.5.s2l` appears as `Act 1`.

### Loading a preset can send its tempo

If a preset contains a manual tempo, does not use Auto BPM and the tempo is not muted, the tempo is sent to all its targets as soon as the preset loads.

### Reset keeps the console type

**Reset** does not change the console type. It belongs to the preset, so check it before you save a new one.

### Devices without 44.1 kHz

The analysis assumes 44.1 kHz. The tool asks for this rate and uses it whenever the device allows it. If the device only offers 48 kHz, frequencies and tempo read about 8 % low. **Workaround:** set the device to 44.1 kHz in the operating system.

### macOS blocks the app

If the package was not notarized, macOS blocks a downloaded copy. Try to open it once, then allow it in *System Settings > Privacy & Security*.

### Not tested yet

The Windows build and package are untested, and this version has not been checked with every supported console.

### Older ETCLabs versions

Version 0.0.3.1.0.2 and earlier contain many problems that are fixed here, and they are no longer supported. Replace them with the current version. Your settings and presets are kept, because both use the same folders.
