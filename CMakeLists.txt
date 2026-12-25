cmake_minimum_required(VERSION 3.16)

# Supported Macs: Apple Silicon with macOS 26 or later (has to be set before project(), ignored on other systems)
set(CMAKE_OSX_ARCHITECTURES "arm64" CACHE STRING "Architectures to build for on macOS")
set(CMAKE_OSX_DEPLOYMENT_TARGET "26.0" CACHE STRING "Minimum macOS version")

project(Sound2Light VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Enable automatic handling of Qt MOC, UIC, and RCC
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Default to Homebrew's Qt5, but respect a path given by the user (-DCMAKE_PREFIX_PATH=...)
if(NOT CMAKE_PREFIX_PATH AND NOT DEFINED ENV{CMAKE_PREFIX_PATH} AND EXISTS "/opt/homebrew/opt/qt@5")
    set(CMAKE_PREFIX_PATH "/opt/homebrew/opt/qt@5")
endif()

# Find Qt5 packages
find_package(Qt5 REQUIRED COMPONENTS
    Core
    Qml
    Quick
    Multimedia
    QuickWidgets
    Network
    Widgets
)

# Source files
set(SOURCES
    src/main.cpp
    src/FFTAnalyzer.cpp
    src/MainController.cpp
    src/MonoAudioBuffer.cpp
    src/QAudioInputWrapper.cpp
    src/ScaledSpectrum.cpp
    src/TriggerFilter.cpp
    src/OSCParser.cpp
    src/TriggerGenerator.cpp
    src/TriggerGuiController.cpp
    src/TriggerOscParameters.cpp
    src/OSCMessage.cpp
    src/OSCMapping.cpp
    src/OSCNetworkManager.cpp
    src/BPMDetector.cpp
    src/BPMOscControler.cpp
    src/BPMTapDetector.cpp
)

# Header files
set(HEADERS
    src/ffft/Array.h
    src/ffft/Array.hpp
    src/ffft/def.h
    src/ffft/DynArray.h
    src/ffft/DynArray.hpp
    src/ffft/FFTReal.h
    src/ffft/FFTReal.hpp
    src/ffft/FFTRealFixLen.h
    src/ffft/FFTRealFixLen.hpp
    src/ffft/FFTRealFixLenParam.h
    src/ffft/FFTRealPassDirect.h
    src/ffft/FFTRealPassDirect.hpp
    src/ffft/FFTRealPassInverse.h
    src/ffft/FFTRealPassInverse.hpp
    src/ffft/FFTRealSelect.h
    src/ffft/FFTRealSelect.hpp
    src/ffft/FFTRealUseTrigo.h
    src/ffft/FFTRealUseTrigo.hpp
    src/ffft/OscSinCos.h
    src/ffft/OscSinCos.hpp
    src/AudioInputInterface.h
    src/BasicFFTInterface.h
    src/FFTAnalyzer.h
    src/FFTRealWrapper.h
    src/MainController.h
    src/MonoAudioBuffer.h
    src/QAudioInputWrapper.h
    src/ScaledSpectrum.h
    src/TriggerGeneratorInterface.h
    src/TriggerFilter.h
    src/OSCParser.h
    src/utils.h
    src/TriggerGenerator.h
    src/TriggerGuiController.h
    src/TriggerOscParameters.h
    src/versionInfo.h
    src/OSCMessage.h
    src/OSCMapping.h
    src/OSCNetworkManager.h
    src/CircularBuffer.h
    src/BPMDetector.h
    src/BPMOscControler.h
    src/BPMTapDetector.h
)

# Resource files
set(RESOURCES
    src/qml.qrc
    src/images.qrc
)

# Create the executable
add_executable(${PROJECT_NAME}
    ${SOURCES}
    ${HEADERS}
    ${RESOURCES}
)

# Link Qt5 libraries
target_link_libraries(${PROJECT_NAME} PRIVATE
    Qt5::Core
    Qt5::Qml
    Qt5::Quick
    Qt5::Multimedia
    Qt5::QuickWidgets
    Qt5::Network
    Qt5::Widgets
)

# Include directories
target_include_directories(${PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${CMAKE_CURRENT_SOURCE_DIR}/src/ffft
)

# Compiler flags
if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(${PROJECT_NAME} PRIVATE -Wall)
endif()

# ------------------------------ Packaging ------------------------------

# The version is only defined in versionInfo.h:
file(STRINGS src/versionInfo.h VERSION_LINE REGEX "VERSION_STRING")
string(REGEX REPLACE ".*\"([0-9.]+)\".*" "\\1" APP_VERSION "${VERSION_LINE}")
string(REGEX MATCH "^[0-9]+\\.[0-9]+\\.[0-9]+" APP_SHORT_VERSION "${APP_VERSION}")

if(APPLE)
    set(APP_ICON ${CMAKE_CURRENT_SOURCE_DIR}/src/images/icons/sound2light.icns)
    target_sources(${PROJECT_NAME} PRIVATE ${APP_ICON})
    set_source_files_properties(${APP_ICON} PROPERTIES MACOSX_PACKAGE_LOCATION Resources)
    set_target_properties(${PROJECT_NAME} PROPERTIES
        MACOSX_BUNDLE TRUE
        MACOSX_BUNDLE_INFO_PLIST ${CMAKE_CURRENT_SOURCE_DIR}/packaging/macos/Info.plist.in
        MACOSX_BUNDLE_BUNDLE_NAME Sound2Light
        MACOSX_BUNDLE_GUI_IDENTIFIER net.proactivellc.sound2light
        MACOSX_BUNDLE_ICON_FILE sound2light.icns
        MACOSX_BUNDLE_SHORT_VERSION_STRING ${APP_SHORT_VERSION}
        MACOSX_BUNDLE_BUNDLE_VERSION ${APP_VERSION}
    )
    set(CODESIGN_IDENTITY "-" CACHE STRING "Identity used to sign the packaged app, \"-\" for an ad-hoc signature")
    set(PACKAGED_TARGET $<TARGET_BUNDLE_DIR:${PROJECT_NAME}>)
    set(PACKAGE_SCRIPT packaging/macos/Package.cmake)
elseif(WIN32)
    # use the app icon and don't open a console window:
    target_sources(${PROJECT_NAME} PRIVATE packaging/windows/Sound2Light.rc)
    set_target_properties(${PROJECT_NAME} PROPERTIES WIN32_EXECUTABLE TRUE)
    set(PACKAGED_TARGET $<TARGET_FILE:${PROJECT_NAME}>)
    set(PACKAGE_SCRIPT packaging/windows/Package.cmake)
endif()

# "cmake --build <dir> --target package_app" creates a package that includes everything from Qt:
if(PACKAGE_SCRIPT)
    get_target_property(QMAKE_EXECUTABLE Qt5::qmake IMPORTED_LOCATION)
    get_filename_component(QT_BIN_DIR ${QMAKE_EXECUTABLE} DIRECTORY)
    add_custom_target(package_app
        COMMAND ${CMAKE_COMMAND}
            -DAPP=${PACKAGED_TARGET}
            -DOUTPUT_DIR=${CMAKE_CURRENT_BINARY_DIR}/package
            -DQT_BIN_DIR=${QT_BIN_DIR}
            -DQML_SOURCE_DIR=${CMAKE_CURRENT_SOURCE_DIR}/src/qml
            -DVERSION=${APP_VERSION}
            -DCODESIGN_IDENTITY=${CODESIGN_IDENTITY}
            -P ${CMAKE_CURRENT_SOURCE_DIR}/${PACKAGE_SCRIPT}
        DEPENDS ${PROJECT_NAME}
        VERBATIM
    )
endif()
