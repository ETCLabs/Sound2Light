# Sound2Light Tool

Sound2Light listens to live audio and turns it into [OSC](https://opensoundcontrol.stanford.edu/) messages for a lighting console. Four adjustable frequency bands, an overall level detector, a silence detector and a tempo (BPM) detector can each drive something on the console: a channel, a submaster, a cue, a macro, an effect rate. The tool can itself be controlled over OSC.

**Built-in message templates:** ETC Eos family, Cobalt 7.2, Cobalt 7.3+, ColorSource, and High End Systems Hog 4. Anything else that accepts OSC can be driven with custom messages.

![Sound2Light main window](doc/screenshot_main_window.png)

*The screenshot predates version 0.0.3.1.0.2. The checkbox labelled "BPM Detection" is now "Auto BPM".*

## Project status

| | |
|---|---|
| Latest tagged version | 0.0.3.1.0.2 (July 2018) |
| Latest source change | March 2019, see [unreleased changes](doc/s2l_changelog.md#unreleased-changes-on-master) |
| Released for | Windows and macOS. Linux builds from source. |
| License | [MIT](LICENSE.txt) |

This is an open-source ETCLabs project that works with Electronic Theatre Controls products. **It is not official ETC software, and ETC Support cannot help with it.**

## Quick start

1. Download the tool from the [releases page](https://github.com/ETCLabs/Sound2Light/releases) and install it.
2. Set up OSC on your console: [Console setup](doc/console-setup.md).
3. In Sound2Light, open **Settings**. Enter the console's IP address, then choose the protocol, console type and audio input.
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
| [Troubleshooting and known issues](doc/troubleshooting.md) | Everyone | Symptoms, fixes, confirmed bugs and workarounds |
| [Files and preset format](doc/file-formats.md) | Advanced users | Where settings live and what each key means |
| [Building from source](doc/building.md) | Developers | Dependencies, build steps, packaging |
| [Architecture](doc/architecture.md) | Developers | Signal chain, classes, how to extend |
| [Changelog](doc/s2l_changelog.md) | Everyone | Version history |

Example files in `doc/`: an Eos show file with a remote-control Magic Sheet (`Sound2Light_Magic_Sheet_Example.esf`) and an interactive demo with preset and show files (`Interactive Demo/`).

The older PDF manuals in [English](doc/Sound2Light_Tool_Manual_en.pdf) and [German](doc/Sound2Light_Tool_Anleitung.pdf) are still included. The English one describes version 0.0.2.1.0.9. Where it disagrees with these pages, follow these pages.

## Contributing

Pull requests for bug fixes and new features are welcome. Start with [Building from source](doc/building.md) and [Architecture](doc/architecture.md). The [known issues](doc/troubleshooting.md#known-issues) are good first contributions.
