// SPDX-License-Identifier: Apache-2.0
// isPackage when its key is not among the requested ones.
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
    func link(_ rel: String, _ dest: String) { try! fm.createSymbolicLink(atPath: p(rel), withDestinationPath: dest) }
}

private func isPackage(_ url: URL) -> String {
    do {
        let values = try url.resourceValues(forKeys: [.isPackageKey])
        return values.isPackage.map { $0 ? "true" : "false" } ?? "nil"
    } catch {
        return "threw"
    }
}

func probe_Foundation_FileManager_resource_values_empty_key_set(_ r: Recorder) {
    let s = Sandbox("resource_values_empty_key_set")
    defer { s.cleanup() }
    s.mkdir("a.app"); s.mkdir("plain")
    for name in ["a.app", "plain"] {
        do {
            let values = try s.u(name).resourceValues(forKeys: [])
            r.record(name, values.isPackage.map { $0 ? "true" : "false" } ?? "nil")
        } catch {
            r.record(name, "threw")
        }
    }
}
