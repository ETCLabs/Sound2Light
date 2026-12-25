<picture>
  <source media="(prefers-color-scheme: dark)" srcset="src/images/icons/logo-dark.svg">
  <img src="src/images/icons/logo-light.svg" alt="Sound2Light" width="480">
</picture>

# Sound2Light Tool

Sound2Light listens to live audio and turns it into [OSC](https://opensoundcontrol.stanford.edu/) messages for a lighting console. Four adjustable frequency bands, an overall level detector, a silence detector and a tempo (BPM) detector can each drive something on the console: a channel, a submaster, a cue, a macro, an effect rate. The tool can itself be controlled over OSC.

> **This is the maintained version of Sound2Light.** It continues the original [ETCLabs project](https://github.com/ETCLabs/Sound2Light), which is abandoned: its last release was in July 2018 and its last commit in March 2019. Use this repository for the current source, fixes and issue reports. See [About this project](#about-this-project).

**Built-in message templates:** ETC Eos family, Cobalt 7.2, Cobalt 7.3+, ColorSource, and High End Systems Hog 4. Anything else that accepts OSC can be driven with custom messages.

![Sound2Light main window](doc/screenshot_main_window.png)

*The screenshot is from an older version. The checkbox labelled "BPM Detection" is now "Auto BPM".*

## Project status

| | |
|---|---|
| Current version | 0.0.4.0.0.0, see the [changelog](doc/s2l_changelog.md) |
| macOS | Apple Silicon, macOS 26 or later. Built, packaged and tested. |
| Windows | Build and packaging scripts are included but have not been tested yet |
| Linux | Can be built from source. Not tested with this version. |
| Consoles | OSC output is tested in software. This version has not been checked with every supported console, so test yours before a show. |
| License | [MIT](LICENSE.txt) |

## Quick start

1. Get the tool from this repository's [releases page](https://github.com/MTLightingDev/Sound2Light/releases). If there is no package for your system yet, [build it from source](doc/building.md).
2. Set up OSC on your console: [Console setup](doc/console-setup.md).
3. In Sound2Light, open **Settings**. Enter the console's IP address, then choose the protocol, console type and audio input. On macOS, allow microphone access when asked.
4. Check the first dot in the status line above the spectrum. With TCP, red means not connected.
5. Play some audio. Leave **Auto Gain** on so the level sets itself.
6. Click the button in the **OSC Message** row under **Bass**, choose a target such as a submaster, and hold **Test** to check that the console responds. Click **OK**.
7. Drag the Bass slider until the band lights up on the beat.

Continue with the [User guide](doc/user-guide.md).

## Documentation

| Document | For | Contents |
|---|---|---|
| [User guide](doc/user-guide.md) | Operators | Every control, triggers, BPM, presets |
| [Console setup](doc/console-setup.md) | Operators | Network and OSC settings for each console |
| [OSC reference](doc/osc-reference.md) | Programmers | Remote control commands, feedback, message templates |
| [Troubleshooting and known issues](doc/troubleshooting.md) | Everyone | Symptoms, fixes, known limits and workarounds |
| [Files and preset format](doc/file-formats.md) | Advanced users | Where settings live and what each key means |
| [Building from source](doc/building.md) | Developers | Dependencies, build steps, packaging |
| [Architecture](doc/architecture.md) | Developers | Signal chain, classes, how to extend |
| [Changelog](doc/s2l_changelog.md) | Everyone | Version history |

`doc/Interactive Demo/` contains a demo with a preset, Eos show files and instructions in English and German.

## About this project

Sound2Light was created at ETCLabs, Electronic Theatre Controls' open-source collection. This repository began as a fork of that project, keeps its full commit history, and is now developed independently.

| Project | Status |
|---|---|
| **This repository** | Maintained. The most current version of Sound2Light. |
| [ETCLabs/Sound2Light](https://github.com/ETCLabs/Sound2Light) | Abandoned and no longer supported. Its 2018 downloads do not contain the fixes made here. |
| [ETCLabs/LuminosusEosEdition](https://github.com/ETCLabs/LuminosusEosEdition) | A separate Eos companion app with some sound-to-light features. Abandoned and no longer supported: its own description says "not maintained anymore". |

**This is unofficial software.** It is not made, endorsed or supported by Electronic Theatre Controls, and ETC Support cannot help with it. ETC, Eos, Cobalt, ColorSource and Hog are names of their respective owners and are used only to describe compatibility.

### Credits

- **Original software:** Copyright (c) 2016 Electronic Theatre Controls, Inc. Written by Tim Henning and Hendrik Noeller at ETCLabs.
- **Current maintenance:** [MTLightingDev](https://github.com/MTLightingDev) and contributors.
- **FFT:** the FFTReal library in `src/ffft/`, by Laurent de Soras.

The original copyright and license notices are kept in [LICENSE.txt](LICENSE.txt) and in the source files. The MIT license requires them to stay in all copies, so keep them if you reuse this code.

## Contributing

Bug reports, fixes and new features are welcome in this repository. Please do not report problems with this version to ETC or ETCLabs. Start with [Building from source](doc/building.md) and [Architecture](doc/architecture.md).
