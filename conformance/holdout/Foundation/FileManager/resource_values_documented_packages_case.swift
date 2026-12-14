// SPDX-License-Identifier: Apache-2.0

import Foundation
import ProbeKit

func probe_Foundation_FileManager_resource_values_documented_packages_case(_ r: Recorder) {
    let manager = FileManager()
    let root = manager.temporaryDirectory.appendingPathComponent("nashi_FM_package_values_case", isDirectory: true)
    try! manager.createDirectory(at: root, withIntermediateDirectories: false, attributes: nil)
    defer { try! manager.removeItem(at: root) }

    for suffix in ["RtFd", "FRAMEWORK", "Kth", "BuNdLe", "TxT"] {
        let directory = root.appendingPathComponent("draft.v2." + suffix, isDirectory: true)
        try! manager.createDirectory(at: directory, withIntermediateDirectories: false, attributes: nil)
        let values = try! directory.resourceValues(forKeys: [.isPackageKey])
        r.record(suffix, values.isPackage.map { $0 ? "true" : "false" } ?? "nil")
    }
}
