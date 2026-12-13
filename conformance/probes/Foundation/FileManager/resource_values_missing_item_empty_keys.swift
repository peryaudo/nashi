// SPDX-License-Identifier: Apache-2.0
// U30: resourceValues with an empty key set on a missing file URL.
import Foundation
import ProbeKit

nonisolated(unsafe) private let fm = FileManager.default

private struct Sandbox {
    let base: String
    init(_ name: String) {
        base = fm.temporaryDirectory.path + "/nashi_FM_" + name
        try? fm.removeItem(atPath: base)
        try! fm.createDirectory(atPath: base, withIntermediateDirectories: true, attributes: nil)
    }
    func cleanup() { try? fm.removeItem(atPath: base) }
    func p(_ rel: String) -> String { base + "/" + rel }
    func u(_ rel: String) -> URL { URL(fileURLWithPath: base + "/" + rel) }
    func mkdir(_ rel: String) { try! fm.createDirectory(atPath: p(rel), withIntermediateDirectories: true, attributes: nil) }
    func write(_ rel: String) { _ = fm.createFile(atPath: p(rel), contents: Data("x".utf8), attributes: nil) }
    func link(_ rel: String, _ dest: String) { try! fm.createSymbolicLink(atPath: p(rel), withDestinationPath: dest) }
}

private func isPackage(_ url: URL, _ keys: Set<URLResourceKey>) -> String {
    do {
        let values = try url.resourceValues(forKeys: keys)
        return values.isPackage.map { $0 ? "true" : "false" } ?? "nil"
    } catch {
        let ns = error as NSError
        return "threw " + ns.domain + " " + String(ns.code)
    }
}

func probe_Foundation_FileManager_resource_values_missing_item_empty_keys(_ r: Recorder) {
    let s = Sandbox("resource_values_missing_item_empty_keys")
    defer { s.cleanup() }
    s.write("file")
    r.record("missing_package_name", isPackage(s.u("gone.app"), []))
    r.record("missing_plain_name", isPackage(s.u("gone"), []))
    r.record("missing_parent", isPackage(s.u("gone/x.app"), []))
    r.record("below_a_file", isPackage(s.u("file/x.app"), []))
}
