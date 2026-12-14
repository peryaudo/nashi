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

private func makeBundle(at root: URL, files: [String] = [],
                        info: [String: Any] = ["CFBundleDevelopmentRegion": "en"]) -> URL {
    let directory = root.appendingPathComponent("Sample.bundle", isDirectory: true)
    plist(info, to: directory.appendingPathComponent("Info.plist"))
    for file in files {
        write(Data("fixture".utf8), to: directory.appendingPathComponent(file))
    }
    return directory
}

func probe_Foundation_Bundle_info_cache(_ r: Recorder) {
    withFixture { root in
        let directory = makeBundle(at: root, info: ["CFBundleIdentifier": "org.nashi.bundle.before"])
        let bundle = Bundle(path: directory.path)!
        r.record("before", bundle.infoDictionary?["CFBundleIdentifier"] as? String)
        plist(["CFBundleIdentifier": "org.nashi.bundle.after"], to: directory.appendingPathComponent("Info.plist"))
        r.record("sameObject", bundle.infoDictionary?["CFBundleIdentifier"] as? String)
        r.record("reopened", Bundle(path: directory.path)?.infoDictionary?["CFBundleIdentifier"] as? String)
    }
}
