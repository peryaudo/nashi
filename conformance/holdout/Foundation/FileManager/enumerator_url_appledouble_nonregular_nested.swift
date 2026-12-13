// SPDX-License-Identifier: Apache-2.0
// U31: AppleDouble-style links and FIFOs below a subdirectory.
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

func probe_Foundation_FileManager_enumerator_url_appledouble_nonregular_nested(_ r: Recorder) {
    let s = Sandbox("enumerator_url_appledouble_nonregular_nested")
    defer { s.cleanup() }
    s.mkdir("t/sub/real")
    s.write("t/sub/real/leaf")
    s.write("t/sub/note")
    s.link("t/sub/._note", "note")
    s.link("t/sub/._real", "real")
    s.link("t/sub/._lost", "missing")
    r.record("made", mkfifo(s.p("t/sub/._queue"), 0o600) == 0)
    r.record("walk", walk(s, []))
    r.record("skips_hidden", walk(s, [.skipsHiddenFiles]))
}
