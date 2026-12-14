// SPDX-License-Identifier: Apache-2.0

import Foundation
import ProbeKit

func probe_Foundation_FileManager_resource_values_documented_package_types(_ r: Recorder) {
    let manager = FileManager()
    let root = manager.temporaryDirectory.appendingPathComponent("nashi_FM_documented_package_values", isDirectory: true)
    try! manager.createDirectory(at: root, withIntermediateDirectories: false, attributes: nil)
    defer { try! manager.removeItem(at: root) }

    // Use the complete extension list from the memo, including the bundle and unknown controls.
    let suffixes = ["app", "plugin", "rtfd", "framework", "mdimporter", "wdgt", "key", "kth", "bundle", "txt", "nashipackagecontrol"]
    for suffix in suffixes {
        let directory = root.appendingPathComponent("sample." + suffix, isDirectory: true)
        try! manager.createDirectory(at: directory, withIntermediateDirectories: false, attributes: nil)
        let values = try! directory.resourceValues(forKeys: [.isPackageKey])
        r.record(suffix, values.isPackage.map { $0 ? "true" : "false" } ?? "nil")
    }
}
