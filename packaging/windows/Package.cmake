# Creates a standalone Sound2Light folder and a ZIP file, used by the "package_app" target.
# Expects: APP (the built exe), OUTPUT_DIR, QT_BIN_DIR, QML_SOURCE_DIR, VERSION

include("${CMAKE_CURRENT_LIST_DIR}/../CheckPackage.cmake")

set(PACKAGE_DIR "${OUTPUT_DIR}/Sound2Light")
file(REMOVE_RECURSE "${PACKAGE_DIR}")
file(MAKE_DIRECTORY "${PACKAGE_DIR}")
file(COPY "${APP}" DESTINATION "${PACKAGE_DIR}")

message(STATUS "Adding Qt libraries, plugins and QML modules")
# windeployqt needs the other Qt tools to be in the PATH:
set(ENV{PATH} "${QT_BIN_DIR};$ENV{PATH}")
execute_process(COMMAND "${QT_BIN_DIR}/windeployqt.exe" --qmldir "${QML_SOURCE_DIR}" --compiler-runtime
    "${PACKAGE_DIR}/Sound2Light.exe" RESULT_VARIABLE RESULT)
if(NOT RESULT EQUAL 0)
    message(FATAL_ERROR "windeployqt failed")
endif()
check_package("${PACKAGE_DIR}")
file(GLOB AUDIO_PLUGINS "${PACKAGE_DIR}/audio/*.dll")
if(NOT AUDIO_PLUGINS)
    message(FATAL_ERROR "Package is incomplete, missing audio plugin")
endif()

set(ZIP "${OUTPUT_DIR}/Sound2Light_${VERSION}_Windows.zip")
file(REMOVE "${ZIP}")
execute_process(COMMAND "${CMAKE_COMMAND}" -E tar cf "${ZIP}" --format=zip Sound2Light
    WORKING_DIRECTORY "${OUTPUT_DIR}" RESULT_VARIABLE RESULT)
if(NOT RESULT EQUAL 0)
    message(FATAL_ERROR "Could not create ${ZIP}")
endif()
message(STATUS "Created ${ZIP}")
