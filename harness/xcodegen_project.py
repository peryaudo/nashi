#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""xcodegen_project.py --source <directory> --out <directory> [--target <name>] [--directory <path>]

Says which project an app's source directory holds and, for an XcodeGen description, writes the
Xcode project that stands for it (oracle/README.md, "XcodeGen descriptions"). The description is
read by nashi's own reader (docs/spec/nashi/XcodeGenProject.md), so nothing of XcodeGen runs here
or on the oracle. Prints one JSON object: `project`, the scenario's name of the project
(`project.yml` or `<name>.xcodeproj`); `target`; `files`, what was written below --out, each to be
placed at the same path in the source directory; and `missing`, what the description names and the
directory lacks. The oracle daemon runs it with an empty environment, since a description may name
environment variables. Warnings and errors, which quote the app, go to stderr.

--directory names the directory of --source that holds the project, where that is not its top
(tools/clone-apps, `project_directory`). The description may then name files beside its directory,
anywhere in --source, and the paths of `files` stay relative to --source.
"""
import argparse
import json
import os
from pathlib import Path
import plistlib
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
# The names of oracle/OracleHost/app_scenario.py, which the tests hold to these.
DESCRIPTION = "project.yml"
GENERATED_PROJECT = "NashiGenerated.xcodeproj"
APPLICATION = "com.apple.product-type.application"
SOURCE_TYPES = {".swift": "sourcecode.swift", ".m": "sourcecode.c.objc", ".mm": "sourcecode.cpp.objcpp",
                ".c": "sourcecode.c.c", ".cc": "sourcecode.cpp.cpp", ".cpp": "sourcecode.cpp.cpp",
                ".metal": "sourcecode.metal"}
RESOURCE_TYPES = {".xcassets": "folder.assetcatalog", ".json": "text.json", ".png": "image.png",
                  ".jpg": "image.jpeg", ".strings": "text.plist.strings", ".stringsdict": "text.plist.stringsdict",
                  ".xcstrings": "text.json.xcstrings", ".storyboard": "file.storyboard", ".xib": "file.xib",
                  ".plist": "text.plist.xml", ".xcprivacy": "text.xml", ".bundle": "wrapper.plug-in"}
# The copy destinations the reader takes, as PBXCopyFilesBuildPhase.dstSubfolderSpec numbers.
COPY_DESTINATIONS = {"wrapper": 1, "resources": 7}


def build_plan(project, *, leave_out_missing=False):
    """What `nashi build --plan` reads of a project; its warnings and errors go to stderr."""
    command = [sys.executable, "-B", str(ROOT / "nashi"), "build", str(project), "--plan", "--json"]
    if leave_out_missing:
        command.append("--leave-out-missing")
    done = subprocess.run(command, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300)
    sys.stderr.write(done.stderr)
    if done.returncode:
        raise ValueError(f"nashi could not read {project} (exit {done.returncode})")
    return json.loads(done.stdout)


def described(source):
    """The one project of a source directory, as `nashi build` chooses it."""
    projects = sorted(entry.name for entry in source.iterdir() if entry.name.endswith(".xcodeproj"))
    if len(projects) == 1:
        return projects[0]
    if projects or not (source / DESCRIPTION).is_file():
        raise ValueError(f"{source} holds no {DESCRIPTION} and no single .xcodeproj")
    return DESCRIPTION


def application(plan, wanted):
    found = [target for target in plan["targets"] if target["product_type"] == APPLICATION
             and target.get("platform", "iOS") in ("iOS", "auto") and wanted in (None, target["name"])]
    if len(found) != 1:
        raise ValueError(f"expected one iOS application target{'' if wanted is None else ' named ' + wanted}, "
                         f"found {len(found)}")
    return found[0]


def inside(top, source, relative):
    """`relative`, a path from the project's directory `source`, which must stay below the source
    directory `top`, all that is sent to the oracle."""
    path = os.path.normpath(relative)
    whole = os.path.normpath(os.path.join(source.relative_to(top), path))
    if os.path.isabs(path) or whole == ".." or whole.startswith(".." + os.sep):
        raise ValueError(f"{relative} is outside the source directory {top}")
    return path


class Objects(dict):
    def add(self, isa, **fields):
        key = "%024X" % (len(self) + 1)
        self[key] = {"isa": isa, **fields}
        return key


def pbxproj(top, source, target):
    """The project of one application target, with one configuration named Debug."""
    objects = Objects()
    children, variants = [], {}

    def reference(relative, kind, name=None, listed=True):
        key = objects.add("PBXFileReference", path=relative, name=name or os.path.basename(relative),
                          lastKnownFileType=kind, sourceTree="SOURCE_ROOT")
        if listed:
            children.append(key)
        return key

    def build_file(reference_key):
        return objects.add("PBXBuildFile", fileRef=reference_key)

    def resource_type(relative):
        if (source / relative).is_dir():
            return RESOURCE_TYPES.get(Path(relative).suffix, "folder")
        return RESOURCE_TYPES.get(Path(relative).suffix, "file")

    sources, resources = [], []
    for relative in target["sources"]:
        relative = inside(top, source, relative)
        kind = SOURCE_TYPES.get(Path(relative).suffix, "file")
        sources.append(build_file(reference(relative, kind)))
    empty = set(target["empty_asset_catalogs"])
    for relative in sorted(set(target["resources"]) | empty):
        relative = inside(top, source, relative)
        suffix = Path(relative).suffix
        if suffix == ".xcdatamodeld":
            raise ValueError(f"unsupported resource {relative}: a Core Data model")
        if suffix in SOURCE_TYPES:
            sources.append(build_file(reference(relative, SOURCE_TYPES[suffix])))
        elif suffix == ".lproj" and (source / relative).is_dir():
            # The files of one name in several languages are one localized resource.
            for child in sorted((source / relative).iterdir()):
                if not child.name.startswith("."):
                    path = f"{relative}/{child.name}"
                    variants.setdefault(child.name, []).append(
                        reference(path, resource_type(path), Path(relative).stem, listed=False))
        else:
            resources.append(build_file(reference(relative, resource_type(relative))))
    for name, localized in sorted(variants.items()):
        group = objects.add("PBXVariantGroup", name=name, children=localized, sourceTree="<group>")
        children.append(group)
        resources.append(build_file(group))

    copies = {}
    for entry in target["copy_files"]:
        relative = inside(top, source, entry["path"])
        key = entry["destination"], entry["subpath"]
        copies.setdefault(key, []).append(build_file(reference(relative, resource_type(relative))))

    package_references, products, linked, known = [], [], [], {}
    for dependency in target["package_dependencies"]:
        if "path" in dependency:
            path = inside(top, source, dependency["path"])
            if not (source / path / "Package.swift").is_file():
                raise ValueError(f"the local package {path} has no Package.swift")
            identity = ("XCLocalSwiftPackageReference", path)
            fields = {"relativePath": path}
        else:
            identity = ("XCRemoteSwiftPackageReference", dependency["repository"])
            fields = {"repositoryURL": dependency["repository"], "requirement": dependency["requirement"]}
        if identity not in known:
            known[identity] = objects.add(identity[0], **fields)
            package_references.append(known[identity])
        product = objects.add("XCSwiftPackageProductDependency", productName=dependency["product"],
                              package=known[identity])
        products.append(product)
        linked.append(objects.add("PBXBuildFile", productRef=product))

    def phase(isa, files, **fields):
        return objects.add(isa, buildActionMask=2147483647, files=files,
                           runOnlyForDeploymentPostprocessing=0, **fields)

    phases = [phase("PBXSourcesBuildPhase", sources), phase("PBXFrameworksBuildPhase", linked),
              phase("PBXResourcesBuildPhase", resources)]
    for (destination, subpath), files in sorted(copies.items()):
        phases.append(phase("PBXCopyFilesBuildPhase", files, dstPath=subpath,
                            dstSubfolderSpec=COPY_DESTINATIONS[destination]))

    settings = dict(target["build_settings"])
    # Xcode's own settings, and the development language, which the project states.
    language = settings.pop("DEVELOPMENT_LANGUAGE", "en")
    # The recorded app is built unsigned, so its entitlements are left out.
    for builtin in ("CONFIGURATION", "PROJECT_NAME", "CODE_SIGN_ENTITLEMENTS"):
        settings.pop(builtin, None)
    # What an iOS application target has in a project XcodeGen writes, where nothing sets it.
    for key, value in (("SDKROOT", "iphoneos"), ("PRODUCT_NAME", "$(TARGET_NAME)"),
                       ("TARGETED_DEVICE_FAMILY", "1,2"), ("CLANG_ENABLE_MODULES", "YES"),
                       ("CLANG_ENABLE_OBJC_ARC", "YES"), ("ALWAYS_SEARCH_USER_PATHS", "NO"),
                       ("LD_RUNPATH_SEARCH_PATHS", "$(inherited) @executable_path/Frameworks")):
        settings.setdefault(key, value)

    name = target["name"]
    product_name = re.sub(r"\$[({]TARGET_NAME[)}]", lambda _: name, settings["PRODUCT_NAME"])
    product = objects.add("PBXFileReference", explicitFileType="wrapper.application",
                          path=product_name + ".app", sourceTree="BUILT_PRODUCTS_DIR")
    product_group = objects.add("PBXGroup", name="Products", children=[product], sourceTree="<group>")
    main_group = objects.add("PBXGroup", children=children + [product_group], sourceTree="<group>")

    def configurations(values):
        configuration = objects.add("XCBuildConfiguration", name="Debug", buildSettings=values)
        return objects.add("XCConfigurationList", buildConfigurations=[configuration],
                           defaultConfigurationName="Debug", defaultConfigurationIsVisible=0)

    native = objects.add("PBXNativeTarget", name=name, productName=name, productReference=product,
                         productType=APPLICATION, buildConfigurationList=configurations(settings),
                         buildPhases=phases, buildRules=[], dependencies=[],
                         packageProductDependencies=products)
    project = objects.add("PBXProject", buildConfigurationList=configurations({}), mainGroup=main_group,
                          productRefGroup=product_group, targets=[native], developmentRegion=language,
                          knownRegions=sorted({language, "Base"} | {Path(r).stem for r in target["resources"]
                                                                    if r.endswith(".lproj")}),
                          packageReferences=package_references, projectDirPath="", projectRoot="",
                          attributes={})
    return plistlib.dumps({"archiveVersion": "1", "objectVersion": "60", "classes": {},
                           "objects": dict(objects), "rootObject": project})


def generate(top, source, wanted):
    """(target name, {path below `top`: bytes}, missing paths) of the description in `source`."""
    if os.path.lexists(source / GENERATED_PROJECT):
        raise ValueError(f"the source already holds {GENERATED_PROJECT}")
    plan = build_plan(source / DESCRIPTION, leave_out_missing=True)
    target = application(plan, wanted)
    if target["target_dependencies"] or target["file_build_settings"]:
        raise ValueError("unsupported application target dependencies or per-file settings")

    def placed(path):
        return os.path.normpath(os.path.join(source.relative_to(top), path))

    files = {}
    if "info_properties" in target:
        files[placed(inside(top, source, target["info_path"]))] = plistlib.dumps(target["info_properties"])
    files[placed(f"{GENERATED_PROJECT}/project.pbxproj")] = pbxproj(top, source, target)
    return target["name"], files, plan["missing"]


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--target")
    parser.add_argument("--directory")
    args = parser.parse_args(argv)
    try:
        top = source = args.source.resolve(strict=True)
        if args.directory is not None:
            source = (top / args.directory).resolve(strict=True)
            if not source.is_relative_to(top) or not source.is_dir():
                raise ValueError(f"{args.directory} is no directory of {top}")
        project = described(source)
        files, missing = {}, []
        if project == DESCRIPTION:
            target, files, missing = generate(top, source, args.target)
        else:
            target = application(build_plan(source / project), args.target)["name"]
        for relative, data in files.items():
            path = args.out / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
    except Exception as error:
        print(f"{type(error).__name__}: {error}", file=sys.stderr)
        return 1
    print(json.dumps({"project": project, "target": target, "files": sorted(files), "missing": missing}))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
