# Sound2Light Tool

The Sound2Light tool converts live audio signals to trigger events that can be sent as OSC messages. It can reproduce the sound-to-light function of the NT/NTX consoles with systems of the Eos-, Cobalt- and ColorSource-family. It can also be remotely controlled by OSC.

## About this ETCLabs Project
The Sound2Light Tool is open-source software designed to interact with Electronic Theatre Controls products. This is not official ETC software.
ETC Support is not familiar with this software and will not be able to assist if issues arise.

We also welcome pull requests for bug fixes and feature additions.

# Download

The current release for Windows and Mac is available here: [Download](https://github.com/ElectronicTheatreControlsLabs/Sound2Light/releases)

The manual can be found here: [Manual](https://github.com/ElectronicTheatreControlsLabs/Sound2Light/blob/master/doc/Sound2Light_Tool_Manual_en.pdf)

# Building

Sound2Light needs CMake 3.16 or later and Qt 5.15 (including Qt Multimedia, Qt Quick Controls 1 and Qt Quick Dialogs).

```
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=<path to Qt 5>
cmake --build build --config Release
```

To create a package that also runs on computers without Qt, build the `package_app` target:

```
cmake --build build --config Release --target package_app
```

The result is a DMG (macOS) or a ZIP file (Windows) in `build/package`. The packaging fails if a required Qt module is missing.

- macOS: Only Apple Silicon Macs with macOS 26 or later are supported. Qt from Homebrew (`brew install qt@5`) is found automatically. If the used Qt libraries need a newer macOS version, the package needs it too. The required version is shown at the end of the packaging.
- macOS: By default the app only has an ad-hoc signature, so macOS blocks it after downloading it until it is allowed in the system settings. To avoid this, it has to be signed with a Developer ID and notarized. The identity can be set with `-DCODESIGN_IDENTITY=<identity>`.

# Screenshot

![screenshot](https://github.com/ElectronicTheatreControlsLabs/Sound2Light/blob/master/doc/screenshot_main_window.png)
