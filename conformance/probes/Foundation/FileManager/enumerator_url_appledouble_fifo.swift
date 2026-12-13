// SPDX-License-Identifier: Apache-2.0
// U31: URL enumeration of FIFOs with AppleDouble-style names.
import Foundation
import ProbeKit
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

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

private func walk(_ s: Sandbox, _ options: FileManager.DirectoryEnumerationOptions) -> [String] {
    var names: [String] = []
    let en = fm.enumerator(at: s.u("t"), includingPropertiesForKeys: nil, options: options, errorHandler: nil)
    while let url = en?.nextObject() as? URL {
        let parts = url.pathComponents
        if let start = parts.lastIndex(of: "t") {
            names.append(parts[(start + 1)...].joined(separator: "/"))
        }
    }
    return names.sorted()
}

private func shallow(_ s: Sandbox) -> [String] {
    let urls = (try? fm.contentsOfDirectory(at: s.u("t"), includingPropertiesForKeys: nil, options: [])) ?? []
    return urls.map { $0.lastPathComponent }.sorted()
}

func probe_Foundation_FileManager_enumerator_url_appledouble_fifo(_ r: Recorder) {
    let s = Sandbox("enumerator_url_appledouble_fifo")
    defer { s.cleanup() }
    s.mkdir("t")
    s.write("t/v")
    r.record("made", [
        mkfifo(s.p("t/._v"), 0o644) == 0,
        mkfifo(s.p("t/._orphan"), 0o644) == 0,
        mkfifo(s.p("t/pipe"), 0o644) == 0,
    ])
    r.record("walk", walk(s, []))
    r.record("shallow", shallow(s))
}
