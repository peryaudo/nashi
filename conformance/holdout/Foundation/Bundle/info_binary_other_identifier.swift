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

func probe_Foundation_Bundle_info_binary_other_identifier(_ r: Recorder) {
    withFixture { root in
        let directory = root.appendingPathComponent("Sample.bundle", isDirectory: true)
            let file = directory.appendingPathComponent("Info.plist")
            try! FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)

        plist(["CFBundleIdentifier": "org.nashi.bundle.other"], to: file, format: .binary)
        let bundle = Bundle(path: directory.path)
        let info = bundle?.infoDictionary
        r.record("keys", info?.keys.sorted())
        r.record("identifier", bundle?.bundleIdentifier)
        let extraKeys = info?.keys.sorted().filter { $0 != "CFBundleIdentifier" } ?? []
        for key in extraKeys {
            if let value = info?[key] as? String {
                let isPath = value == bundle?.bundlePath || value == file.path
                    || value == file.resolvingSymlinksInPath().path
                r.record("addedStringIsPath." + key, isPath)
            }
        }
    }
}
