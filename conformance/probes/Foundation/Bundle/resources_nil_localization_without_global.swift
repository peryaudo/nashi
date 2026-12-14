// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_resources_nil_localization_without_global(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: directory) }
    let plist = directory.appendingPathComponent("Info.plist")
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleDevelopmentRegion": "en"], format: .xml, options: 0)
    try! info.write(to: plist)
    for name in ["en.lproj/selected.txt"] {
        let file = directory.appendingPathComponent(name)
        try! fm.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! Data("fixture".utf8).write(to: file)
    }
    let bundle = Bundle(url: directory)!
    r.record("implicit", bundle.urls(forResourcesWithExtension: "txt", subdirectory: nil)?.map { $0.lastPathComponent })
    r.record("nilLocalization", bundle.urls(forResourcesWithExtension: "txt", subdirectory: nil, localization: nil)?.map { $0.lastPathComponent })
}
