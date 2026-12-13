// SPDX-License-Identifier: Apache-2.0
// Items that cannot be packages: regular files with package suffixes, suffixless directories.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_resource_values_is_package_no_extension_or_directory(_ r: Recorder) {
    let fm = FileManager.default
    let base = fm.temporaryDirectory.path + "/nashi_FM_is_package_no_extension_or_directory"
    try? fm.removeItem(atPath: base)
    try! fm.createDirectory(atPath: base, withIntermediateDirectories: true, attributes: nil)
    defer { try? fm.removeItem(atPath: base) }

    let directories = ["app", "bundle", "shaped/Contents"]
    let files = ["shaped/Contents/Info.plist", "a.app", "b.bundle", "c.rtfd", "D.APP", "noext"]
    for name in directories {
        try! fm.createDirectory(atPath: base + "/" + name, withIntermediateDirectories: true, attributes: nil)
    }
    for name in files {
        _ = fm.createFile(atPath: base + "/" + name, contents: Data("x".utf8), attributes: nil)
    }
    for name in ["app", "bundle", "shaped", "a.app", "b.bundle", "c.rtfd", "D.APP", "noext"] {
        let values = try? URL(fileURLWithPath: base + "/" + name).resourceValues(forKeys: [.isPackageKey])
        r.record("isPackage_" + name, values?.isPackage.map { $0 ? "true" : "false" } ?? "nil")
    }
}
