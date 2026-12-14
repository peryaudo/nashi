// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func withFixture(_ body: (URL) -> Void) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }
    body(root)
}

private func write(_ data: Data, to file: URL) {
    try! FileManager.default.createDirectory(
        at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! data.write(to: file)
}

private func plist(_ values: [String: Any], to file: URL,
                   format: PropertyListSerialization.PropertyListFormat = .xml) {
    write(try! PropertyListSerialization.data(fromPropertyList: values, format: format, options: 0),
          to: file)
}

func probe_Foundation_Bundle_resources_creation_order(_ r: Recorder) {
    withFixture { root in
        let names = ["kiwi", "lime", "fig", "pear", "plum", "grape", "apple", "peach", "mango", "melon"]
        for (label, order) in [("forward", names), ("reverse", Array(names.reversed()))] {
            let directory = root.appendingPathComponent(label + ".bundle", isDirectory: true)
            for name in order {
                write(Data(), to: directory.appendingPathComponent(name + ".txt"))
            }
            let bundle = Bundle(url: directory)!
            r.record(label, bundle.urls(forResourcesWithExtension: "txt", subdirectory: nil)?
                .map { $0.lastPathComponent })
            r.record(label + "First", bundle.url(forResource: nil, withExtension: "txt")?.lastPathComponent)
        }
    }
}
