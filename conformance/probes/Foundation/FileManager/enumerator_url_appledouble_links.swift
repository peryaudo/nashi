// SPDX-License-Identifier: Apache-2.0
// U31: URL enumeration of symbolic links with AppleDouble-style names.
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

func probe_Foundation_FileManager_enumerator_url_appledouble_links(_ r: Recorder) {
    let s = Sandbox("enumerator_url_appledouble_links")
    defer { s.cleanup() }
    s.mkdir("t/d")
    s.write("t/v")
    s.write("t/d/in")
    s.write("t/w")
    s.write("t/x")
    s.link("t/._v", "v")
    s.link("t/._d", "d")
    s.link("t/._w", "nowhere")
    s.link("t/._orphan", "x")
    s.link("t/plain_link", "v")
    r.record("walk", walk(s, []))
    r.record("shallow", shallow(s))
}
