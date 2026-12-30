# Behavior tests

Each test is one program which asserts how macOS behaves. The same source builds against Cocoa and GNUstep, and
macOS is the reference: if it disagrees with a test, change the test.

On macOS:

    cmake -S tests/behavior -B build/behavior
    cmake --build build/behavior
    ctest --test-dir build/behavior --output-on-failure

With GNUstep (Linux shown):

    conan install tests/behavior --profile:a=profiles/gnustep-linux --output-folder=build/behavior
    cmake -S tests/behavior -B build/behavior -DCMAKE_TOOLCHAIN_FILE="$PWD/build/behavior/conan_toolchain.cmake" \
        -DCMAKE_BUILD_TYPE=Release
    cmake --build build/behavior
    . build/behavior/conanrun.sh
    ctest --test-dir build/behavior --output-on-failure

Tests which GNUstep does not pass yet have the `known-failure` label; `ctest -LE known-failure` leaves them out.

The HTTP tests need Python 3: `run-with-server.py` starts a server on 127.0.0.1 for each of them.
