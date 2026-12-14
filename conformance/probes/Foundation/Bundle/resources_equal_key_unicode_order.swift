// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_resources_equal_key_unicode_order(_ r: Recorder) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }

    // Canonically decomposed UTF-32LE gives both names the CRC-32C checksum 0x5c556332.
    // Raw UTF-8 puts fö first. Canonical decomposition puts é first.
    let first = "é" + String(repeating: "a", count: 32) + ".txt"
    let second = "föabaaabbbbababaabbbbabaaababbabba.txt"
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleDevelopmentRegion": "en"], format: .xml, options: 0)

    func enumerate(_ name: String, creating files: [String]) -> [[Int]] {
        let directory = root.appendingPathComponent(name, isDirectory: true)
        try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
        try! info.write(to: directory.appendingPathComponent("Info.plist"))
        for file in files {
            try! Data("fixture".utf8).write(to: directory.appendingPathComponent(file))
        }
        let bundle = Bundle(url: directory)!
        return bundle.paths(forResourcesOfType: "txt", inDirectory: nil).map {
            URL(fileURLWithPath: $0).lastPathComponent.utf8.map { Int($0) }
        }
    }

    r.record("forward", enumerate("Forward.bundle", creating: [first, second]))
    r.record("reverse", enumerate("Reverse.bundle", creating: [second, first]))
}
