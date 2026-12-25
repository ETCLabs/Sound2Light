# Checks that everything that is loaded at runtime is part of the package.
# A missing module is not noticed when starting the app, but some dialogs silently don't work
# (i.e. all QML files that use a MessageDialog need QtQuick.PrivateWidgets).

function(check_package QML_DIR)
    foreach(MODULE
            QtQuick.2
            QtQuick/Controls
            QtQuick/Controls/Styles
            QtQuick/Dialogs
            QtQuick/Layouts
            QtQuick/PrivateWidgets
            QtQuick/Window.2
            Qt/labs/folderlistmodel)
        if(NOT EXISTS "${QML_DIR}/${MODULE}/qmldir")
            message(FATAL_ERROR "Package is incomplete, missing QML module: ${MODULE}")
        endif()
    endforeach()
    # these modules don't work without their library:
    foreach(MODULE QtQuick/Dialogs QtQuick/PrivateWidgets Qt/labs/folderlistmodel)
        file(GLOB LIBRARIES "${QML_DIR}/${MODULE}/*.dll" "${QML_DIR}/${MODULE}/*.dylib")
        if(NOT LIBRARIES)
            message(FATAL_ERROR "Package is incomplete, missing library of QML module: ${MODULE}")
        endif()
    endforeach()
endfunction()
