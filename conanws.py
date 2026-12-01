import importlib.util
import os
import sys
from types import SimpleNamespace

import yaml
from conan import Workspace


# Packages which only make sense on Windows; they're left out of the workspace on other platforms.
WINDOWS_ONLY_PACKAGES = {"gnustep-back", "gnustep-winuxtheme"}

# macOS provides Foundation and AppKit natively, so the gnustep package is the only one which gets built there.
MACOS_PACKAGES = {"gnustep"}

# The MSYS2 build doesn't cover the whole stack yet; only the packages up to gnustep-gui are built there.
MSYS2_PACKAGES = {"libobjc2", "libdispatch", "gnustep-make", "gnustep-base", "gnustep-gui"}

# MSYSTEM is set by MSYS2 shells (e.g. UCRT64), which Conan inherits when it runs from there.
IS_MSYS2 = bool(os.environ.get("MSYSTEM"))


class MyWorkspace(Workspace):
   """
   More info: https://docs.conan.io/2/incubating.html#workspaces
   """
   def name(self):
      return "conan-gnustep"

   def packages(self):
      # Compute the reference (including the build and prerelease version) using the same code as
      # gnustep-helpers, because the recipes can't be asked for it: Conan loads them without python_requires.
      path = os.path.join(self.folder, "gnustep-helpers", "package_version.py")
      spec = importlib.util.spec_from_file_location("package_version", path)
      package_version = importlib.util.module_from_spec(spec)
      spec.loader.exec_module(package_version)

      packages = []

      for package in super().packages():
         package = dict(package)

         package_name = os.path.basename(os.path.normpath(package["path"]))

         if IS_MSYS2 and package_name not in MSYS2_PACKAGES:
            continue

         if sys.platform == "darwin" and package_name not in MACOS_PACKAGES:
            continue

         if sys.platform != "win32" and package_name in WINDOWS_ONLY_PACKAGES:
            continue

         if "ref" not in package:
            recipe_folder = os.path.normpath(os.path.join(self.folder, package["path"]))
            name = os.path.basename(recipe_folder)

            with open(os.path.join(recipe_folder, "conandata.yml")) as stream:
               base_version = next(iter(yaml.safe_load(stream)["sources"]))

            package_stub = SimpleNamespace(name=name, version=base_version, recipe_folder=recipe_folder)
            version = package_version.get_package_version(package_stub) or base_version
            package["ref"] = f"{name}/{version}"

         packages.append(package)

      return packages
