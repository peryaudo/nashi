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

private func relative(_ path: String?, to root: URL) -> String? {
    guard let path else { return nil }
    let prefix = root.path
    if path == prefix { return "." }
    if path.hasPrefix(prefix + "/") { return String(path.dropFirst(prefix.count + 1)) }
    let resolved = root.resolvingSymlinksInPath().path
    if path == resolved { return "." }
    if path.hasPrefix(resolved + "/") { return String(path.dropFirst(resolved.count + 1)) }
    return "(outside fixture)"
}

func probe_Foundation_Bundle_resource_regional_variant(_ r: Recorder) {
    withFixture { root in
        let directory = root.appendingPathComponent("Sample.bundle", isDirectory: true)
        plist(["CFBundleDevelopmentRegion": "en"], to: directory.appendingPathComponent("Info.plist"))
        write(Data(), to: directory.appendingPathComponent("en-AU.lproj/sample.txt"))
        let bundle = Bundle(url: directory)!
        r.record("resource", relative(bundle.url(forResource: "sample", withExtension: "txt")?.path, to: directory))
    }
}
