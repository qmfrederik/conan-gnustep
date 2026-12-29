from conan import ConanFile
from conan.errors import ConanInvalidConfiguration
from conan.tools.cmake import CMake, cmake_layout
from conan.tools.env import Environment
import os


class WinUXThemeDemoConan(ConanFile):
    settings = "os", "arch", "compiler", "build_type"
    generators = "CMakeDeps", "CMakeToolchain", "VirtualRunEnv"
    # Versions (or ranges) of the packages which carry the fixes. Local builds of a branch or of uncommitted changes
    # get pre-release versions (e.g. 0.33.0-g1aadf72+2), which sort before the release and are never picked by a range.
    options = {"gnustep_gui": ["ANY"], "gnustep_winuxtheme": ["ANY"]}
    default_options = {"gnustep_gui": "[^0.33.0]", "gnustep_winuxtheme": "[^1.0.0]"}

    def validate(self):
        if self.settings.os != "Windows":
            raise ConanInvalidConfiguration("The WinUXTheme demo is only supported on Windows; on macOS, build it with CMake")

    def layout(self):
        cmake_layout(self)

    def requirements(self):
        self.requires("gnustep-base/[^1.32.0]")
        # Force, so that gnustep-back and gnustep-winuxtheme use this gnustep-gui too, even if it's a pre-release.
        self.requires(f"gnustep-gui/{self.options.gnustep_gui}", force=True)
        self.requires("libobjc2/[^2.2.1]")
        # Not linked, but loaded at run time: the backend bundle and the theme bundle
        self.requires("gnustep-back/[^0.33.0]")
        self.requires(f"gnustep-winuxtheme/{self.options.gnustep_winuxtheme}")

    def generate(self):
        # Neither gnustep-gui (Images, ...) nor gnustep-winuxtheme (Themes/WinUXTheme.theme) export the location
        # of their resources, so make GNUstep search their lib/GNUstep folders, like gnustep-back does for its bundle.
        env = Environment()
        for name in ("gnustep-gui", "gnustep-winuxtheme"):
            package_folder = self.dependencies[name].package_folder
            env.append_path("GNUSTEP_EXTRA_LIBRARY_PATHS", os.path.join(package_folder, "lib", "GNUstep"))
        env.vars(self, scope="run").save_script("gnustepresourcesenv")

    def build(self):
        cmake = CMake(self)
        cmake.configure()
        cmake.build()
