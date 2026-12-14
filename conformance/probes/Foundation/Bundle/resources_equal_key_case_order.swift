// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_resources_equal_key_case_order(_ r: Recorder) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }

    // Case-folded UTF-32LE gives both names the CRC-32C checksum 0x9dc538ab.
    // Raw UTF-8 puts the uppercase Z first. Case folding puts the lowercase a first.
    let first = "Z" + String(repeating: "a", count: 32) + ".txt"
    let second = "abababaabaabbbaaaaababbabbabbaaba.txt"
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleDevelopmentRegion": "en"], format: .xml, options: 0)

    func enumerate(_ name: String, creating files: [String]) -> [String] {
        let directory = root.appendingPathComponent(name, isDirectory: true)
        try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
        try! info.write(to: directory.appendingPathComponent("Info.plist"))
        for file in files {
            try! Data("fixture".utf8).write(to: directory.appendingPathComponent(file))
        }
        let bundle = Bundle(url: directory)!
        return bundle.paths(forResourcesOfType: "txt", inDirectory: nil).map {
            URL(fileURLWithPath: $0).lastPathComponent
        }
    }

    r.record("forward", enumerate("Forward.bundle", creating: [first, second]))
    r.record("reverse", enumerate("Reverse.bundle", creating: [second, first]))
}
