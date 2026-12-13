// SPDX-License-Identifier: Apache-2.0
// isPackage of links to a package and of package-named links to a file.
import Foundation
import ProbeKit

nonisolated(unsafe) private let fm = FileManager.default

private struct Sandbox {
    let base: String
    init(_ name: String) {
        base = fm.temporaryDirectory.path + "/nashi_FMH_" + name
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

private func isPackage(_ url: URL) -> String {
    do {
        let values = try url.resourceValues(forKeys: [.isPackageKey])
        return values.isPackage.map { $0 ? "true" : "false" } ?? "nil"
    } catch {
        return "threw"
    }
}

func probe_Foundation_FileManager_resource_values_symlink_other(_ r: Recorder) {
    let s = Sandbox("resource_values_symlink_other")
    defer { s.cleanup() }
    s.mkdir("real.rtfd"); s.write("data")
    s.link("shortcut", "real.rtfd")
    s.link("alias.bundle", "data")
    s.link("twice", "shortcut")
    for name in ["shortcut", "alias.bundle", "twice"] {
        r.record(name, isPackage(s.u(name)))
    }
}
