// SPDX-License-Identifier: Apache-2.0
// isPackage of empty directories across the suffixes the enumeration probes sampled.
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

func probe_Foundation_FileManager_resource_values_package_suffixes(_ r: Recorder) {
    let s = Sandbox("resource_values_package_suffixes")
    defer { s.cleanup() }
    let suffixes = [
        "app", "appex", "band", "bundle", "dSYM", "imovielibrary", "kext", "key", "lpdf", "mdimporter",
        "menu", "mpkg", "numbers", "pages", "pages-tef", "photoslibrary", "pkg", "plugin", "ppp", "prefPane",
        "qlgenerator", "rtfd", "saver", "scptd", "service", "systemextension", "template", "theater", "wdgt", "xpc",
        "framework", "xcodeproj", "txt", "app.bak",
    ]
    for suffix in suffixes {
        s.mkdir("d." + suffix)
        r.record(suffix, isPackage(s.u("d." + suffix)))
    }
}
