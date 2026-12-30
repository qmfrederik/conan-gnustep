cmake_minimum_required(VERSION 3.16)
project(BehaviorTests LANGUAGES C)

# The same sources run against Cocoa (the reference) and GNUstep.
if(NOT APPLE)
    find_package(gnustep REQUIRED CONFIG)
endif()

enable_testing()

# behavior_test(<name> [<argument>...]): builds <name>.m and runs it as the test <name>.
function(behavior_test name)
    add_executable(${name} ${name}.m)
    if(APPLE)
        target_link_libraries(${name} PRIVATE "-framework Cocoa")
    else()
        target_link_libraries(${name} PRIVATE gnustep::gnustep)
    endif()
    add_test(NAME ${name} COMMAND ${name} ${ARGN})
    set_tests_properties(${name} PROPERTIES TIMEOUT 60)
endfunction()

behavior_test(textview-context-menu)
behavior_test(json-nested-invalid-values)
behavior_test(remove-objects-at-indexes)
behavior_test(userdefaults-string-for-key -BehaviorArgument 42)
behavior_test(dictionary-subclass-enumeration)
behavior_test(calendardate-copy)
behavior_test(scanner-double-precision)
behavior_test(data-write-error)
behavior_test(class-from-string)
behavior_test(cookie-default-path)
behavior_test(tableview-vertical-drag-default)
behavior_test(xml-normalize-text-nodes)
behavior_test(xml-entity-reference)
behavior_test(xml-validate-error)
behavior_test(symlink-destination)
behavior_test(predicate-iskindofclass)
behavior_test(rect-from-string)

# Tests which are expected to fail on GNUstep until the library is patched. Remove a test from this list together
# with adding its patch.
if(NOT APPLE)
    set_tests_properties(
        textview-context-menu
        json-nested-invalid-values
        remove-objects-at-indexes
        userdefaults-string-for-key
        dictionary-subclass-enumeration
        calendardate-copy
        scanner-double-precision
        data-write-error
        class-from-string
        cookie-default-path
        tableview-vertical-drag-default
        xml-normalize-text-nodes
        xml-entity-reference
        xml-validate-error
        symlink-destination
        predicate-iskindofclass
        rect-from-string
        PROPERTIES LABELS known-failure)
endif()
