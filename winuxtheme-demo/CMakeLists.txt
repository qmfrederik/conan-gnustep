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

# One test per table measurement (see measure.m), so that a hang is limited to
# one case, which CTest stops and reports with its output so far.
enable_testing()
set(MEASUREMENTS narrow unfitted capped last-hidden middle-hidden no-columns)
foreach(mode fixed autoresize)
    foreach(measurement IN LISTS MEASUREMENTS)
        add_test(NAME measure/${mode}/${measurement}
                 COMMAND WinUXThemeDemo -measure ${mode}/${measurement})
        set_tests_properties(measure/${mode}/${measurement} PROPERTIES TIMEOUT 30)
    endforeach()
endforeach()
