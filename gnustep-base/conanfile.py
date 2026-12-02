from conan import ConanFile
from conan.tools.gnu import Autotools, AutotoolsDeps, AutotoolsToolchain, PkgConfig, PkgConfigDeps
from conan.tools.files import get, apply_conandata_patches, copy, rmdir, mkdir, save, load
from conan.tools.build import cross_building
from conan.tools.env import Environment, VirtualRunEnv

import os
import yaml

class GnustepBaseRecipe(ConanFile):
    name = "gnustep-base"
    version = "1.32.0"
    if os.getenv("CI"):
        revision_mode = "scm"
    package_type = "library"
    license = "LGPL-2.1"
    url = "https://github.com/gnustep/libs-base"
    description = "The GNUstep Base Library is a library of general-purpose, non-graphical Objective C objects."
    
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
        if self.options.objc_runtime == "ng":
            self.requires("libobjc2/[^2.2.1]")
            # Foundation.h includes dispatch/dispatch.h, so the headers (and the defines libdispatch needs consumers to set)
            # have to propagate to the packages which use gnustep-base
            self.requires("libdispatch/[^6.4.0]", transitive_headers=True, transitive_libs=True)

        self.requires("libffi/3.4.8")
        self.requires("libxml2/2.15.4")
        self.requires("libxslt/1.1.45")

        if self.settings.os != "Windows":
            self.requires("gnutls/3.8.7")
        else:
            # libcurl will bring in OpenSSL as a dependency, but be explicit about the version number
            # so we can get a prebuilt version of OpenSSL
            self.requires("openssl/3.6.5")

        self.requires("icu/78.2")
        self.requires("libcurl/8.23.0")
        self.requires("libiconv/1.17")
        self.tool_requires("gnustep-make/[^2.9.3]")

    def config_options(self):
        if self.settings.os == "Windows":
            self.options.rm_safe("fPIC")

    def configure(self):
        # Embed the ICU data; the default "archive" needs an icudt*.dat file at runtime, which isn't packaged.
        # On Windows the icu recipe always embeds the data and has no such option.
        if self.settings.os != "Windows":
            self.options["icu"].data_packaging = "static"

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
        
        # We don't have a gnutls build for Windows, yet
        if self.settings.os == "Windows":
            tc.configure_args.append("--disable-tls")

        # GNUstep makefiles are imported via gnustep-make, don't use the config file
        tc.configure_args.append("--disable-importing-config-file")

        # Force the use of a relative value for srcdir.  Some configure checks will inject
        # the value of srcdir into a C source file, like this:
        # #include "$srcdir/config/config.reuseaddr.c"
        # If $srcdir contains a Unix-like path (e.g. /c/Users/...), this path will be passed
        # through the compiler (clang) which is expecting Windows-like paths, resulting
        # in build failures.
        tc.configure_args.append("--srcdir=.")

        if self.options.objc_runtime == "ng" and self.settings.os != "Windows":
            # ELF only; the lld MinGW driver (clang in MSYS2) rejects --rpath-link as an unknown argument
            libdispatch_package_folder = self.dependencies["libdispatch"].package_folder
            env.append("LDFLAGS", f"-Wl,-rpath-link={libdispatch_package_folder}/libs/")

        # On Windows, force targetting native Windows, even when building in an MSYS2 shell
        self.python_requires["gnustep-helpers"].module.configure_windows_host(self, tc)

        # On Windows, use a copy of pkgconf which ships via Conan
        self.python_requires["gnustep-helpers"].module.configure_windows_pkgconf(self, env)

        # On Windows, running the test requires the Source/obj folder to be in PATH, not just LD_LIBRARY_PATH
        if self.settings.os == "Windows":
            env.append_path("PATH", os.path.join(self.build_folder, "Source/obj"))

        tc.generate(env)

        deps = PkgConfigDeps(self)
        deps.generate()

        deps = AutotoolsDeps(self)
        deps.generate()

    def build(self):
        def yes_no(opt): return "yes" if opt else "no"

        autotools = Autotools(self)
        autotools.configure()
        autotools.make()

        if not self.conf.get("tools.build:skip_test", default=False):
            # Build tests for release to match CRT of DLLs (for Windows compatibility).
            test_with_debug=yes_no(self.settings.build_type == "Debug")
            autotools.make(
                target="check",
                args=[f"GSMAKEOPTIONS='debug={test_with_debug}'"])

    @property
    def _pc_data_path(self):
        return os.path.join(self.package_folder, "res", "pc_data.yml")

    def package(self):
        autotools = Autotools(self)
        autotools.install()

        # Make install copies the additional makefiles into $DESTDIR/${gnustep_make_package_folder}/share/GNUstep/Makefiles/,
        # but gnustep_make_package_folder is a fully qualified path (/home/user/.conan/p/b/{package}/p/share/GNUstep/Makefiles/);
        # we fix that here.  We copy the entire gnustep
        # This always runs in a GNU-like context (Linux or MSYS), so we can assume Unix paths.
        gnustep_makefiles = self.dependencies.build["gnustep-make"].buildenv_info.vars(self)["GNUSTEP_MAKEFILES"]
        # Strip the trailing "/" to make the path relative
        src = os.path.join(self.package_folder, gnustep_makefiles[1:], "Additional")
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
            self, "share/GNUstep/Makefiles/Additional/base.make")

        # Extract compiler options, and cache them for use by package_info
        pc_dir = os.path.join(self.package_folder, "lib", "pkgconfig")
        pc_env = Environment()
        if self.python_requires["gnustep-helpers"].module.is_mingw(self):
            # On MSYS2, Conan runs commands in a login shell, which resets PKG_CONFIG_PATH (the one set by PkgConfig below)
            # to the MSYS2 prefix. It leaves PKG_CONFIG_LIBDIR alone, so use that to find the .pc file.
            pc_env.define("PKG_CONFIG_LIBDIR", pc_dir)

        with pc_env.vars(self).apply():
            pkg_config = PkgConfig(self, "gnustep-base", self.python_requires["gnustep-helpers"].module.msys_path(self, pc_dir))
            # PkgConfig runs pkg-config when the properties are accessed, so read them while the environment is applied
            pc_cflags = pkg_config.cflags
            pc_defines = pkg_config.defines

        pc_data = {
            "cflags": [],
            "defines": []
        }

        cflags = ["-fexceptions", "-fobjc-exceptions", "-fobjc-runtime=", "-fblocks"]
        for cflag in cflags:
            value = next((x for x in pc_cflags if x.startswith(cflag)),None)
            if value:
                pc_data["cflags"].append(value)

        # Export the defines which influence the behavior of GNUstep, but prevent generic defines,
        # such as NDEBUG or GSWARN and GSDIAGNOSE from being exported here; the user should be in control of those.
        defines = ["GNUSTEP_RUNTIME", "_NONFRAGILE_ABI", "GNUSTEP_BASE_LIBRARY", "GNUSTEP_WITH_DLL", "_NATIVE_OBJC_EXCEPTIONS"]
        for define in defines:
            value = next((x for x in pc_defines if x.startswith(define)),None)
            if value:
                pc_data["defines"].append(value)

        mkdir(self, os.path.dirname(self._pc_data_path))
        save(self, self._pc_data_path, yaml.dump(pc_data))

    def _read_pc_data(self):
        if os.path.exists(self._pc_data_path):
            return yaml.safe_load(load(self, self._pc_data_path))

        # Editable packages (conan workspace) never run package(), so pc_data.yml doesn't exist, and configure
        # hasn't run yet when dependents are installed. Use the values configure produces for the default setup.
        pc_data = {
            "cflags": ["-fexceptions", "-fobjc-exceptions"],
            "defines": ["_NATIVE_OBJC_EXCEPTIONS"]
        }

        if self.options.objc_runtime == "ng":
            pc_data["cflags"] += ["-fobjc-runtime=gnustep-2.2", "-fblocks"]
            pc_data["defines"] += ["GNUSTEP_RUNTIME=1", "_NONFRAGILE_ABI=1", "GNUSTEP_BASE_LIBRARY=1"]

        if self.settings.os == "Windows":
            pc_data["defines"].append("GNUSTEP_WITH_DLL=1")

        return pc_data

    def package_info(self):
        pc_data = self._read_pc_data()

        self.cpp_info.libs = ["gnustep-base"]
        self.cpp_info.defines.extend(pc_data["defines"])
        self.cpp_info.cflags.extend(pc_data["cflags"])
        # cflags are not applied to C++ sources, including Objective C++ (.mm)
        self.cpp_info.cxxflags.extend(pc_data["cflags"])
        
        if self.options.objc_runtime == "gnu":
            self.cpp_info.cflags.append("-fconstant-string-class=NSConstantString")
            self.cpp_info.cxxflags.append("-fconstant-string-class=NSConstantString")
            self.cpp_info.system_libs = ["objc"]

        # Have the child build systems pick up the GNUstep base.make makefile
        self.python_requires["gnustep-helpers"].module.gnustep_register_additional_makefiles(self, "base.make")

        # Let the build systems of dependents find the headers and library of this package
        self.python_requires["gnustep-helpers"].module.gnustep_register_library_paths(self)
