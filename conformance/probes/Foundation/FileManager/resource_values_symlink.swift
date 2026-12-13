// SPDX-License-Identifier: Apache-2.0
// isPackage of symbolic links: by the name of the link or of its target.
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

func probe_Foundation_FileManager_resource_values_symlink(_ r: Recorder) {
    let s = Sandbox("resource_values_symlink")
    defer { s.cleanup() }
    s.mkdir("real.app"); s.mkdir("plain")
    s.link("toApp", "real.app")
    s.link("named.app", "plain")
    s.link("dangling.app", "absent")
    for name in ["toApp", "named.app", "dangling.app"] {
        r.record(name, isPackage(s.u(name)))
    }
}
