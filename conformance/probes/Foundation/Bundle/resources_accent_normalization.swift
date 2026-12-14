// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_resources_accent_normalization(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: directory) }
    let plist = directory.appendingPathComponent("Info.plist")
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleDevelopmentRegion": "en"], format: .xml, options: 0)
    try! info.write(to: plist)
    for name in ["Éclair.txt", "e\u{301}tage.txt", "Étoile.txt", "eagle.txt"] {
        let file = directory.appendingPathComponent(name)
        try! fm.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! Data("fixture".utf8).write(to: file)
    }
    let bundle = Bundle(url: directory)!
    let files = bundle.urls(forResourcesWithExtension: "txt", subdirectory: nil)
    r.record("scalarOrder", files?.map {
        ($0.lastPathComponent as String?)?.unicodeScalars.map { Int($0.value) }
    })
}
