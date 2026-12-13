// SPDX-License-Identifier: Apache-2.0
// Package skipping from a package root, over mixed-case and file entries.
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

// Paths relative to the walk's root, from the URL's components so that no container path is recorded.
private func visited(_ s: Sandbox, _ root: String, _ options: FileManager.DirectoryEnumerationOptions) -> [String] {
    var seq: [String] = []
    let en = fm.enumerator(at: s.u(root), includingPropertiesForKeys: nil, options: options, errorHandler: nil)
    while let url = en?.nextObject() as? URL {
        let level = en?.level ?? 1
        seq.append(url.pathComponents.suffix(level).joined(separator: "/"))
    }
    return seq.sorted()
}

func probe_Foundation_FileManager_enumerator_url_package_root_and_case(_ r: Recorder) {
    let s = Sandbox("enumerator_url_package_root_and_case")
    defer { s.cleanup() }
    s.mkdir("r.bundle/A.Plugin"); s.write("r.bundle/A.Plugin/x")
    s.mkdir("r.bundle/c.PKG"); s.write("r.bundle/c.PKG/z")
    s.mkdir("r.bundle/d"); s.write("r.bundle/d/y"); s.write("r.bundle/e.app")
    r.record("skipping", visited(s, "r.bundle", [.skipsPackageDescendants]))
    r.record("noOption", visited(s, "r.bundle", []))
}
