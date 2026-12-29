cmake_minimum_required(VERSION 3.16)
project(WinUXThemeDemo LANGUAGES C)

add_executable(WinUXThemeDemo main.m measure.m)

if(APPLE)
    # Native Cocoa, which doesn't need any Conan packages
    target_link_libraries(WinUXThemeDemo PRIVATE "-framework Cocoa")
else()
    find_package(gnustep-gui REQUIRED CONFIG)
    find_package(gnustep-base REQUIRED CONFIG)
    target_link_libraries(WinUXThemeDemo PRIVATE
        gnustep-gui::gnustep-gui
        gnustep-base::gnustep-base)
endif()
