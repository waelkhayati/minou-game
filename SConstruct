#!/usr/bin/env python
import os

from SCons.Script import Default, Environment, Glob, SConscript


local_env = Environment(tools=["default"], PLATFORM="")
env = SConscript("godot-cpp/SConstruct", {"api_version": "4.7", "env": local_env})
env.Append(CPPPATH=["native/src"])

platform = env["platform"]
if platform == "android":
    env["SHLIBPREFIX"] = "lib"

suffix = env["suffix"].replace(".dev", "").replace(".universal", "")
library_name = "{}minou{}{}".format(
    env.subst("$SHLIBPREFIX"), suffix, env.subst("$SHLIBSUFFIX")
)
build_directory = os.path.join("native", "build", platform)
os.makedirs(build_directory, exist_ok=True)

library = env.SharedLibrary(
    os.path.join(build_directory, library_name),
    source=Glob("native/src/*.cpp"),
)
installed_library = env.Install(os.path.join("project", "bin", platform), library)
Default([library, installed_library])
