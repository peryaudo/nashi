// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func withBundle(
    _ files: [String: Data],
    developmentRegion: String? = "en",
    _ observe: (Bundle) -> Void
) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let directory = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    try! manager.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try! manager.removeItem(at: root) }

    if let developmentRegion {
        let info = ["CFBundleDevelopmentRegion": developmentRegion]
        let data = try! PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        try! data.write(to: directory.appendingPathComponent("Info.plist"))
    }
    for (path, data) in files.sorted(by: { $0.key < $1.key }) {
        let file = directory.appendingPathComponent(path)
        try! manager.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! data.write(to: file)
    }
    observe(Bundle(path: directory.path)!)
}

func probe_Foundation_LocalizedStrings_uncached_table_rewrite(_ r: Recorder) {
    withBundle(["en.lproj/Other.nocache.strings": Data(#""k" = "original";"#.utf8)]) { bundle in
        r.record("first", bundle.localizedString(forKey: "k", value: "D", table: "Other.nocache"))
        let file = bundle.bundleURL.appendingPathComponent("en.lproj/Other.nocache.strings")
        try! Data(#""k" = "replacement";"#.utf8).write(to: file, options: .atomic)
        r.record("sameBundle", bundle.localizedString(forKey: "k", value: "D", table: "Other.nocache"))
        let reopened = Bundle(path: bundle.bundlePath)!
        r.record("reopenedBundle", reopened.localizedString(forKey: "k", value: "D", table: "Other.nocache"))
    }
}
