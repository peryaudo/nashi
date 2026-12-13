// SPDX-License-Identifier: Apache-2.0
// U29: isPackage of URLs that are not file URLs.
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

func probe_Foundation_FileManager_resource_values_non_file_url(_ r: Recorder) {
    let s = Sandbox("resource_values_non_file_url")
    defer { s.cleanup() }
    s.mkdir("bare.app")
    var existing = URLComponents()
    existing.scheme = "http"
    existing.host = "example.invalid"
    existing.path = s.p("bare.app")
    let inputs: [(String, String)] = [
        ("http_package_name", "http://example.invalid/x.app"),
        ("http_plain_name", "http://example.invalid/x"),
        ("custom_scheme", "nashiprobe:x.app"),
    ]
    for (label, text) in inputs {
        r.record(label + "_empty_keys", isPackage(URL(string: text)!, []))
        r.record(label + "_package_key", isPackage(URL(string: text)!, [.isPackageKey]))
    }
    r.record("http_existing_path_empty_keys", isPackage(existing.url!, []))
    r.record("http_existing_path_package_key", isPackage(existing.url!, [.isPackageKey]))
}
