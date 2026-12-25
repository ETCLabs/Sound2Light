# Building from source

## Requirements

- CMake 3.16 or later and a C++17 compiler
- **Qt 5.15** with the modules Core, Qml, Quick, QuickWidgets, Multimedia, Network and Widgets
- The QML modules Qt Quick Controls 1, Dialogs, Layouts, PrivateWidgets and `Qt.labs.folderlistmodel`

**Qt 6 will not work** without porting. The interface uses Qt Quick Controls 1, and the audio input uses `QAudioInput` and `QAudioDeviceInfo` in their Qt 5 form.

All other code, including the FFTReal library in `src/ffft/`, is in the repository.

### Status of each platform

| Platform | Status |
|---|---|
| macOS 26 or later, Apple Silicon | Built, packaged and tested with Qt 5.15 from Homebrew |
| Windows | The build and packaging scripts have not been tested yet |
| Linux | Not tested with the current version. There is no packaging script. |

Intel Macs and older macOS versions are not supported.

## macOS

```bash
brew install cmake qt@5
git clone https://github.com/MTLightingDev/Sound2Light.git
cd Sound2Light
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
open build/Sound2Light.app
```

Qt from Homebrew is found automatically. For another Qt installation, add `-DCMAKE_PREFIX_PATH=<path to Qt 5>`.

## Windows

Install Qt 5.15 and a matching compiler (MSVC or MinGW), then run in a Qt command prompt:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=<path to Qt 5>
cmake --build build --config Release
```

## Linux (Debian, Ubuntu)

```bash
sudo apt-get install build-essential cmake qtbase5-dev qtdeclarative5-dev \
  qtmultimedia5-dev libqt5multimedia5-plugins \
  qml-module-qtquick2 qml-module-qtquick-window2 \
  qml-module-qtquick-controls qml-module-qtquick-dialogs \
  qml-module-qtquick-layouts qml-module-qtquick-privatewidgets \
  qml-module-qt-labs-folderlistmodel qml-module-qt-labs-settings

git clone https://github.com/MTLightingDev/Sound2Light.git
cd Sound2Light
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
./build/Sound2Light
```

## Packaging

The `package_app` target creates a package that also runs on computers without Qt:

```bash
cmake --build build --config Release --target package_app
```

The result is in `build/package`: a DMG on macOS, a ZIP file on Windows. Packaging stops with an error if a required Qt module is missing.

### macOS signing

- The app is only signed ad hoc by default. macOS then blocks a downloaded copy until the user allows it in *System Settings > Privacy & Security*.
- To avoid this, sign the app with a Developer ID and notarize it. Set the identity with `-DCODESIGN_IDENTITY=<identity>`. Notarization is not part of the script.
- If the Qt libraries need a newer macOS version than the app, so does the package. The required version is shown at the end of the packaging.

## The qmake project

`src/S2L.pro` is the older project file. It still compiles, with a harmless warning about a missing `QCircularBuffer.h`, but CMake is the supported way to build. **Do not use qmake for a macOS app:** its bundle has no microphone permission text, which macOS requires before an app may use audio input.

`src/sound2light_installer_data_windows.zip` holds the original Windows installer project from 2016, including an old build. It is kept for reference and is not used.

## Icon and logo

The drawings are the SVG files in `src/images/icons/`. After changing them, run `src/images/icons/make.sh` on a Mac to create the icon files, splash screen and About image again.

## Making a release

1. Set `VERSION_STRING` in `src/versionInfo.h`. The app bundle and package names use it too.
2. Increase `SETTINGS_FORMAT_VERSION` only if old presets can no longer be read. Files with a lower number are rejected.
3. Update [the changelog](s2l_changelog.md).
4. Tag the commit as `v<version>`.
5. Build the packages with `package_app` and attach them to a release in this repository.

## Tests

The repository has no automated tests. The OSC side can be tested without audio hardware: choose UDP, send commands to the Rx port and read the replies on the Tx port. With no input signal the Silence trigger is active, which gives you a trigger to test with.
