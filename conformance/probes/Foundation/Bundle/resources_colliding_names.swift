// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_resources_colliding_names(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: directory) }
    let plist = directory.appendingPathComponent("Info.plist")
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleDevelopmentRegion": "en"], format: .xml, options: 0)
    try! info.write(to: plist)
    for name in ["item44cz127690.txt", "itemd4fzb11e61.txt", "sentinel.txt"] {
        let file = directory.appendingPathComponent(name)
        try! fm.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! Data("fixture".utf8).write(to: file)
    }
    let bundle = Bundle(url: directory)!
    let paths = bundle.paths(forResourcesOfType: "txt", inDirectory: nil)
    let members = paths.map { String($0.dropFirst(bundle.bundlePath.count + 1)) }
    r.record("paths", members)
    r.record("sorted", members.sorted())
}
