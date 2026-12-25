# Building from source

## Requirements

- A C++11 compiler
- **Qt 5** with the modules Qml, Quick, QuickWidgets, Multimedia, Network and Widgets
- The QML modules Qt Quick Controls 1, Dialogs, Layouts and `Qt.labs.folderlistmodel`

**Qt 6 will not work** without porting. The interface uses Qt Quick Controls 1, and the audio input uses `QAudioInput` and `QAudioDeviceInfo` in their Qt 5 form.

All other code, including the FFTReal library in `src/ffft/`, is in the repository.

### Tested configuration

The current source was built without changes on Ubuntu 24.04 with Qt 5.15.13 and GCC. The build gave a few compiler warnings and no errors. The program started, and its OSC functions worked over UDP and TCP. The test machine had no audio device or display, so audio capture and the dialogs were not tested. Windows and macOS builds were not tested for this documentation.

## Linux (Debian, Ubuntu)

```bash
sudo apt-get install build-essential qt5-qmake qtbase5-dev qtdeclarative5-dev \
  qtmultimedia5-dev libqt5multimedia5-plugins \
  qml-module-qtquick2 qml-module-qtquick-window2 \
  qml-module-qtquick-controls qml-module-qtquick-dialogs \
  qml-module-qtquick-layouts qml-module-qtquick-privatewidgets \
  qml-module-qt-labs-folderlistmodel qml-module-qt-labs-settings

git clone https://github.com/ETCLabs/Sound2Light.git
mkdir Sound2Light-build && cd Sound2Light-build
qmake ../Sound2Light/src/S2L.pro
make -j"$(nproc)"
./s2l
```

If `qmake` is not found or runs another version, use `/usr/lib/qt5/bin/qmake`.

## Windows and macOS

1. Install Qt 5 with a matching compiler (MinGW or MSVC on Windows, Xcode on macOS) and Qt Creator.
2. Open `src/S2L.pro` in Qt Creator and choose a Qt 5 kit.
3. Build and run.

From a Qt command prompt, `qmake` followed by `mingw32-make`, `nmake` or `make` does the same.

On current macOS versions, an app needs an `NSMicrophoneUsageDescription` entry in its `Info.plist` to use audio input. The project does not provide one, so you may need to add it.

## Packaging

Qt's deployment tools copy the required libraries. Point them at the QML sources so they find the QML modules:

```bash
windeployqt --qmldir path\to\src\qml s2l.exe      # Windows
macdeployqt s2l.app -qmldir=path/to/src/qml -dmg  # macOS
```

### The original Windows installer

`src/sound2light_installer_data_windows.zip` holds a Qt Installer Framework project from 2016, including an old `s2l.exe` and its libraries. To reuse it:

1. Unpack it and replace everything in `packages/com.etcconnect.s2l/data/` with your deployed build. Keep `etcicon.ico`, which the shortcuts use.
2. Update the versions and dates in `config/config.xml` and `packages/com.etcconnect.s2l/meta/package.xml`.
3. Correct the path to `binarycreator.exe` in `create_installer.bat`, which expects Qt Installer Framework 2.0.1 in `C:\Qt`, and run it.

## Making a release

1. Set `VERSION_STRING` in `src/versionInfo.h`.
2. Increase `SETTINGS_FORMAT_VERSION` only if old presets can no longer be read. Files with a lower number are rejected.
3. Update [the changelog](s2l_changelog.md).
4. Tag the commit as `v<version>`.

## Tests

The project has no automated tests. The OSC side can be tested without audio hardware: choose UDP, send commands to the Rx port and read the replies on the Tx port. With no input signal the Silence trigger is active, which gives you a trigger to test with.
