from conan import ConanFile
from conan.tools.files import copy
import os

class GnustepRecipe(ConanFile):
    name = "gnustep"
    version = "0.1"
    if os.getenv("CI"):
        revision_mode = "scm"
    package_type = "library"
    license = "MIT"
    url = "https://github.com/qmfrederik/conan-gnustep"
    description = "A convenience package which provides GNUstep base and GUI libraries."

    # Binary configuration
    settings = {"os", "compiler", "build_type", "arch"}
    options = {"shared": [True, False], "fPIC": [True, False], "objc_runtime": ["gnu", "ng"]}
    default_options = {"shared": True, "fPIC": True, "objc_runtime": "ng"}
    python_requires = "gnustep-helpers/0.3"

    def export_sources(self):
        copy(self, "CMakeLists.txt", self.recipe_folder, self.export_sources_folder)

    def init(self):
        if not isinstance(self.python_requires, str):
            self.version = self.python_requires["gnustep-helpers"].module.get_package_version(self)

    def configure(self):
        # macOS provides Foundation and AppKit natively, so no Objective C runtime needs to be selected.
        if self.settings.os == "Macos":
            self.options.rm_safe("objc_runtime")

    def requirements(self):
        # On macOS, use the native Foundation and AppKit frameworks (see package_info) instead of GNUstep.
        if self.settings.os == "Macos":
            return

        # Depend on gnustep-base, gnustep-gui and libobjc2, and mark both the headers and libs as transitive.
        # This will ensure that any package which requires this gnustep package will automatically be able to
        # include the gnustep-base, gnustep-gui and libobj2 headers, and automatically link with these libraries.
        self.requires("gnustep-base/[^1.31.1]", transitive_headers=True, transitive_libs=True)
        self.requires("gnustep-gui/[^0.32.0]", transitive_headers=True, transitive_libs=True)
        
        if self.options.objc_runtime == "ng":
            self.requires("libobjc2/[^2.2.1]", transitive_headers=True, transitive_libs=True)

    def build_requirements(self):
        if self.settings.os != "Macos":
            self.tool_requires("gnustep-make/[^2.9.3]")

    def layout(self):
        self.cpp.package.includedirs = []

    def package_info(self):
        if self.settings.os == "Macos":
            self.cpp_info.frameworks = ["Foundation", "AppKit"]
