// SPDX-License-Identifier: Apache-2.0
// isPackage of items that do not exist.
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

func probe_Foundation_FileManager_resource_values_missing_item(_ r: Recorder) {
    let s = Sandbox("resource_values_missing_item")
    defer { s.cleanup() }
    for name in ["gone", "gone.app"] {
        do {
            let values = try s.u(name).resourceValues(forKeys: [.isPackageKey])
            r.record(name + "_threw", false)
            r.record(name + "_isPackage", values.isPackage.map { $0 ? "true" : "false" } ?? "nil")
        } catch {
            let ns = error as NSError
            r.record(name + "_threw", true)
            r.record(name + "_domain", ns.domain)
            r.record(name + "_code", ns.code)
            if let under = ns.userInfo[NSUnderlyingErrorKey] as? NSError {
                r.record(name + "_underlyingDomain", under.domain)
                r.record(name + "_underlyingCode", under.code)
            }
        }
    }
}
