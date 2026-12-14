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

func probe_Foundation_Bundle_localizations_creation_order(_ r: Recorder) {
    withFixture { root in
        let names = ["en", "fr", "ja", "de", "it", "es", "ko", "nl", "sv", "pt-BR"]
        for (label, order) in [("forward", names), ("reverse", Array(names.reversed()))] {
            let directory = root.appendingPathComponent(label + ".bundle", isDirectory: true)
            for name in order {
                write(Data(), to: directory.appendingPathComponent(name + ".lproj/sample.txt"))
            }
            let bundle = Bundle(url: directory)!
            r.record(label, bundle.localizations)
        }
    }
}
