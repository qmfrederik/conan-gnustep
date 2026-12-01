from conan import ConanFile
from conan.tools.build import can_run
from conan.tools.cmake import cmake_layout, CMake
import os

class TestPackageConan(ConanFile):
    settings = "os", "arch", "compiler", "build_type"
    generators = "CMakeDeps", "CMakeToolchain"
    options = {"objc_runtime": ["gnu", "ng"]}
    default_options = {"objc_runtime": "ng"}

    def layout(self):
        cmake_layout(self)

    def requirements(self):
        self.requires(self.tested_reference_str)
        
        if self.options.objc_runtime == "ng":
            self.requires("libobjc2/[^2.2.1]")

    def build(self):
        cmake = CMake(self)
        cmake.configure()
        cmake.build()

    def test(self):
        if can_run(self):
            self.run(os.path.normpath(os.path.join(self.build_folder, self.cpp.build.bindir, "test_package")), env="conanrun")
            self.run(os.path.normpath(os.path.join(self.build_folder, self.cpp.build.bindir, "test_package_objcxx")), env="conanrun")
