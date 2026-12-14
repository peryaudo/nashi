// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_info_identifier_numeric_string(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
        .appendingPathExtension("bundle")
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: directory) }

    let plist = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleIdentifier": "42"], format: .xml, options: 0)
    try! plist.write(to: directory.appendingPathComponent("Info.plist"))
    r.record("identifier", Bundle(path: directory.path)?.bundleIdentifier)
}
