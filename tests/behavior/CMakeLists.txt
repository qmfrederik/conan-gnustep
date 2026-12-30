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
behavior_test(string-composed-enumeration)
behavior_test(url-relative-resolution)
behavior_test(integer-value-overflow)
behavior_test(json-large-numbers)
behavior_test(number-formatter-decimal)
behavior_test(byte-count-formatter)
behavior_test(characterset-supplementary)
behavior_test(string-read-error)
behavior_test(filemanager-error-codes)
behavior_test(plist-deep-nesting)

# One test per method, all built from the same source
add_executable(long-input long-input.m)
if(APPLE)
    target_link_libraries(long-input PRIVATE "-framework Cocoa")
else()
    target_link_libraries(long-input PRIVATE gnustep::gnustep)
endif()
foreach(input selector protocol path template host)
    add_test(NAME long-input/${input} COMMAND long-input ${input})
    set_tests_properties(long-input/${input} PROPERTIES TIMEOUT 60)
endforeach()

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
        string-composed-enumeration
        url-relative-resolution
        integer-value-overflow
        json-large-numbers
        number-formatter-decimal
        byte-count-formatter
        characterset-supplementary
        string-read-error
        filemanager-error-codes
        plist-deep-nesting
        long-input/selector
        long-input/protocol
        long-input/path
        long-input/template
        long-input/host
        PROPERTIES LABELS known-failure)
endif()
