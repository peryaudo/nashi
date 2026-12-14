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

func probe_Foundation_Bundle_url_other_regular_file(_ r: Recorder) {
    withFixture { root in
        let file = root.appendingPathComponent("regular.bundle", isDirectory: false)
        write(Data("other fixture".utf8), to: file)
        let bundle = Bundle(url: file)
        r.record("created", bundle != nil)
        r.record("identifier", bundle?.bundleIdentifier)
        r.record("infoKeys", bundle?.infoDictionary?.keys.sorted())
        r.record("localizations", bundle?.localizations)
        r.record("path", relative(bundle?.bundlePath, to: root))
    }
}
