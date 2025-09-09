cmake_minimum_required(VERSION 3.16)
project(firstProject VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Tìm tất cả components cần thiết trong một lần
find_package(Qt6 REQUIRED COMPONENTS Quick SerialPort)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appfirstProject
    main.cpp
    app.rc
)

# 🟢 Add resource qrc đúng cách
qt_add_resources(APP_RESOURCES resources.qrc)
target_sources(appfirstProject PRIVATE ${APP_RESOURCES})

qt_add_qml_module(appfirstProject
    URI firstProject
    VERSION 1.0
    QML_FILES
        Main.qml
        RESOURCES app.rc
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
set_target_properties(appfirstProject PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appfirstProject
    PRIVATE
    Qt6::Quick
    Qt6::SerialPort
)

include(GNUInstallDirs)
install(TARGETS appfirstProject
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
