from conan import ConanFile
from conan.tools.gnu import Autotools, AutotoolsDeps, AutotoolsToolchain, PkgConfigDeps
from conan.tools.files import get, apply_conandata_patches, replace_in_file, copy, rmdir
from conan.tools.build import cross_building
from conan.tools.env import VirtualRunEnv
from pathlib import Path
import os

class GnustepGuiRecipe(ConanFile):
    name = "gnustep-gui"
    version = "0.33.0"
    if os.getenv("CI"):
        revision_mode = "scm"
    package_type = "library"
    license = "LGPL-2.1"
    url = "https://github.com/gnustep/libs-gui"
    description = "The GNUstep gui library is a library of graphical user interface classes written completely in the Objective-C language; the classes are based upon Apple's Cocoa framework (which came from the OpenStep specification)."
    
    # Binary configuration
    settings = "os", "compiler", "build_type", "arch"
    options = {"shared": [True, False], "fPIC": [True, False], "objc_runtime": ["gnu", "ng"]}
    default_options = {"shared": True, "fPIC": True, "objc_runtime": "ng"}
    exports_sources = "*.patch"
    python_requires = "gnustep-helpers/0.3"

    def init(self):
        if not isinstance(self.python_requires, str):
            self.version = self.python_requires["gnustep-helpers"].module.get_package_version(self)

    def source(self):
        get(self, **sorted(self.conan_data["sources"].values())[0])
        apply_conandata_patches(self)

    def requirements(self):
        self.requires("gnustep-base/[^1.32.0]")
        self.requires("libjpeg/[>=9e]")
        self.requires("libtiff/[^4.7.0]")
        self.requires("libpng/[^1.6.50]")
        self.requires("giflib/[^5.2.2]")
        self.requires("icu/78.2")
        self.tool_requires("gnustep-make/[^2.9.3]")

    def config_options(self):
        if self.settings.os == "Windows":
            self.options.rm_safe("fPIC")

    def build_requirements(self):
        # Require a MSYS2 shell on Windows (for Autotools support)
        self.python_requires["gnustep-helpers"].module.windows_build_requirements(self)

    def generate(self):
        if not cross_building(self):
            # Expose LD_LIBRARY_PATH when there are shared dependencies,
            # as configure tries to run a test executable (when not cross-building)
            env = VirtualRunEnv(self)
            env.generate(scope="build")

        tc = AutotoolsToolchain(self)
        env = tc.environment()
        tc.configure_args.append("--disable-importing-config-file")

        # Force the use of a relative value for srcdir.  Some configure checks will inject
        # the value of srcdir into a C source file, like this:
        # #include "$srcdir/config/config.reuseaddr.c"
        # If $srcdir contains a Unix-like path (e.g. /c/Users/...), this path will be passed
        # through the compiler (clang) which is expecting Windows-like paths, resulting
        # in build failures.
        tc.configure_args.append("--srcdir=.")

        # On Windows, force targetting native Windows, even when building in an MSYS2 shell
        self.python_requires["gnustep-helpers"].module.configure_windows_host(self, tc)

        # On Windows, use a copy of pkgconf which ships via Conan
        self.python_requires["gnustep-helpers"].module.configure_windows_pkgconf(self, env)

        if self.settings.os == "Windows" and self.settings.compiler.get_safe("runtime"):
            # When building for MSVC (cl-like compilers), the Conan packages for libjpeg ship with a library named
            # libjpeg.lib (as opposed to jpeg.lib); account for this by using -llibjpeg instead of -ljpeg.
            # The MSYS2 build uses a GNU-like clang without a runtime setting, for which the library is named jpeg.
            # Another approach for fixing this would be to patch the upstream configure script to use pkgconfig
            # to find libjpeg.
            replace_in_file(
                self,
                os.path.join(self.source_folder, "configure"),
                "-ljpeg",
                "-llibjpeg",
            )

        tc.generate(env)

        deps = PkgConfigDeps(self)
        deps.generate()

        deps = AutotoolsDeps(self)
        deps.generate()

    def build(self):
        autotools = Autotools(self)
        autotools.configure()
        autotools.make()

    def package(self):
        autotools = Autotools(self)

        # gnustep-gui 0.33 runs the GSspell it just built to register the spell checker languages after installing.
        # That doesn't work when packaging: gnustep-gui's shared library can't be found when running GSspell, and the
        # languages would be registered with the GNUstep installation of the build machine, not with the package
        # (https://github.com/gnustep/libs-gui/issues/1045).
        # The gui makefiles only use CROSS_COMPILING to skip such steps (GSspell, make_services).
        autotools.install(args=["CROSS_COMPILING=yes"])

        # Make install copies the additional makefiles into $DESTDIR/${gnustep_make_package_folder}/share/GNUstep/Makefiles/,
        # but gnustep_make_package_folder is a fully qualified path (/home/user/.conan/p/b/{package}/p/share/GNUstep/Makefiles/);
        # we fix that here.  This always runs in a GNU-like context (Linux or MSYS), so we can assume Unix paths.
        # There may be a prefix to /home (e.g. /github/home in GitHub Actions).  On Windows, there may be no 'home' in the path.
        src = sorted(Path(self.package_folder).glob("**/.conan2/p/**/Makefiles/Additional"))[0]
        dst = os.path.join(self.package_folder, "share/GNUstep/Makefiles/Additional/")

        copy(
            self,
            "*.make",
            src=src,
            dst = dst)

        if self.settings.os == "Windows":
            rmdir(self, os.path.join(self.package_folder, "c"))
        else:
            rmdir(self, os.path.join(self.package_folder, "home"))

        self.python_requires["gnustep-helpers"].module.strip_absolute_paths(
            self, "share/GNUstep/Makefiles/Additional/gui.make")

    def package_info(self):
        self.cpp_info.libs = ["gnustep-gui"]

        # Have the child build systems pick up the GNUstep gui.make makefile
        self.python_requires["gnustep-helpers"].module.gnustep_register_additional_makefiles(self, "gui.make")

        # Let the build systems of dependents find the headers and library of this package
        self.python_requires["gnustep-helpers"].module.gnustep_register_library_paths(self)
