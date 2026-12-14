// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_resources_development_fallback(_ r: Recorder) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }

    let directory = root.appendingPathComponent("Sample.bundle", isDirectory: true)
    for file in ["en.lproj/anchor.dat", "fr.lproj/development.txt"] {
        let url = directory.appendingPathComponent(file)
        try! fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! Data("fixture".utf8).write(to: url)
    }
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleDevelopmentRegion": "fr"], format: .xml, options: 0)
    try! info.write(to: directory.appendingPathComponent("Info.plist"))

    let bundle = Bundle(url: directory)!
    r.record("preferred", bundle.preferredLocalizations)
    let single = bundle.path(forResource: "development", ofType: "txt")
    r.record("single", single.map { String($0.dropFirst(bundle.bundlePath.count + 1)) })
    let plural = bundle.paths(forResourcesOfType: "txt", inDirectory: nil)
    r.record("plural", plural.map { String($0.dropFirst(bundle.bundlePath.count + 1)) })
}
