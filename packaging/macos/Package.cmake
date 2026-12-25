# Creates a standalone Sound2Light.app and a DMG, used by the "package_app" target.
# Expects: APP (the built app), OUTPUT_DIR, QT_BIN_DIR, QML_SOURCE_DIR, VERSION, CODESIGN_IDENTITY

include("${CMAKE_CURRENT_LIST_DIR}/../CheckPackage.cmake")

function(run)
    execute_process(COMMAND ${ARGV} RESULT_VARIABLE RESULT OUTPUT_VARIABLE OUTPUT ERROR_VARIABLE OUTPUT)
    if(NOT RESULT EQUAL 0)
        message(FATAL_ERROR "Command failed: ${ARGV}\n${OUTPUT}")
    endif()
endfunction()

# work on a copy, to not change the app that is used for development:
set(STAGE_DIR "${OUTPUT_DIR}/dmg")
set(PACKAGED_APP "${STAGE_DIR}/Sound2Light.app")
file(REMOVE_RECURSE "${STAGE_DIR}")
file(MAKE_DIRECTORY "${STAGE_DIR}")
file(COPY "${APP}" DESTINATION "${STAGE_DIR}")

message(STATUS "Adding Qt libraries, plugins and QML modules")
run("${QT_BIN_DIR}/macdeployqt" "${PACKAGED_APP}" "-qmldir=${QML_SOURCE_DIR}" -verbose=1)
check_package("${PACKAGED_APP}/Contents/Resources/qml")
if(NOT EXISTS "${PACKAGED_APP}/Contents/PlugIns/audio/libqtaudio_coreaudio.dylib")
    message(FATAL_ERROR "Package is incomplete, missing audio plugin")
endif()

# The app only starts on the macOS version that all of its libraries support, so find the highest one.
# Also check that no library outside of the package is used:
set(MINIMUM_MACOS "0")
file(GLOB_RECURSE FILES LIST_DIRECTORIES false "${PACKAGED_APP}/Contents/*")
foreach(FILE IN LISTS FILES)
    if(IS_SYMLINK "${FILE}")
        continue()
    endif()
    execute_process(COMMAND otool -l "${FILE}" OUTPUT_VARIABLE COMMANDS ERROR_QUIET)
    if(NOT COMMANDS MATCHES "Load command")
        continue()
    endif()
    if(COMMANDS MATCHES " minos ([0-9.]+)" AND CMAKE_MATCH_1 VERSION_GREATER MINIMUM_MACOS)
        set(MINIMUM_MACOS "${CMAKE_MATCH_1}")
    endif()
    # only LC_LOAD_DYLIB is relevant, LC_ID_DYLIB is just the name of the library itself:
    string(REGEX MATCHALL "cmd LC_LOAD[A-Z_]*DYLIB[^\n]*\n[^\n]*\n *name [^\n]*" DEPENDENCIES "${COMMANDS}")
    foreach(DEPENDENCY IN LISTS DEPENDENCIES)
        string(REGEX REPLACE ".* name ([^\n]*) \\(offset.*" "\\1" NAME "${DEPENDENCY}")
        if(NOT NAME MATCHES "^(@|/usr/lib/|/System/)")
            message(FATAL_ERROR "Package is not standalone, ${FILE} uses ${NAME}")
        endif()
    endforeach()
endforeach()
if(MINIMUM_MACOS STREQUAL "0")
    message(FATAL_ERROR "Could not find out the required macOS version")
endif()
run(plutil -replace LSMinimumSystemVersion -string "${MINIMUM_MACOS}" "${PACKAGED_APP}/Contents/Info.plist")

# This has to be the last change of the app.
# The default identity "-" creates an ad-hoc signature, this is enough to run the app on Apple Silicon:
message(STATUS "Signing the app")
run(codesign --force --deep --sign "${CODESIGN_IDENTITY}" "${PACKAGED_APP}")
run(codesign --verify --deep --strict "${PACKAGED_APP}")

message(STATUS "Creating the DMG")
execute_process(COMMAND lipo -archs "${PACKAGED_APP}/Contents/MacOS/Sound2Light"
    OUTPUT_VARIABLE ARCHS OUTPUT_STRIP_TRAILING_WHITESPACE)
string(REPLACE " " "-" ARCHS "${ARCHS}")
set(DMG "${OUTPUT_DIR}/Sound2Light_${VERSION}_macOS_${ARCHS}.dmg")
file(CREATE_LINK /Applications "${STAGE_DIR}/Applications" SYMBOLIC)
run(hdiutil create -volname Sound2Light -srcfolder "${STAGE_DIR}" -format UDZO -ov "${DMG}")

message(STATUS "Created ${DMG} (requires macOS ${MINIMUM_MACOS} or later, ${ARCHS})")
