// SPDX-License-Identifier: Apache-2.0
// U33, U34: extension visibility and date on a file of mode 0o400.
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
    func mask(_ text: String) -> String {
        var t = text
        var forms = ["/private" + base, base]
        if base.hasPrefix("/private") { forms.append(String(base.dropFirst(8))) }
        for f in forms { t = t.replacingOccurrences(of: f, with: "<T>") }
        return t
    }
    func rel(_ path: String) -> String {
        let m = mask(path)
        if m == "<T>" { return "." }
        return m.hasPrefix("<T>/") ? String(m.dropFirst(4)) : m
    }
    func write(_ rel: String, _ text: String) { _ = fm.createFile(atPath: p(rel), contents: Data(text.utf8), attributes: nil) }
    func mkdir(_ rel: String) { try? fm.createDirectory(atPath: p(rel), withIntermediateDirectories: true, attributes: nil) }
    func link(_ rel: String, _ dest: String) { try? fm.createSymbolicLink(atPath: p(rel), withDestinationPath: dest) }
    func read(_ rel: String) -> String? { fm.contents(atPath: p(rel)).flatMap { String(data: $0, encoding: .utf8) } }
    func exists(_ rel: String) -> Bool { fm.fileExists(atPath: p(rel)) }
    func list(_ rel: String = "") -> [String] { ((try? fm.contentsOfDirectory(atPath: rel.isEmpty ? base : p(rel))) ?? []).sorted() }
    func tree(_ rel: String = "") -> [String] { ((try? fm.subpathsOfDirectory(atPath: rel.isEmpty ? base : p(rel))) ?? []).sorted() }
}

private func info(_ error: any Error, _ s: Sandbox) -> [String: Any] {
    let ns = error as NSError
    var d: [String: Any] = ["threw": true, "domain": ns.domain, "code": ns.code, "keys": ns.userInfo.keys.sorted()]
    d["description"] = s.mask(ns.localizedDescription)
    if let path = ns.userInfo[NSFilePathErrorKey] as? String { d["path"] = s.rel(path) }
    if let url = ns.userInfo[NSURLErrorKey] as? URL { d["url"] = s.rel(url.path) }
    if let under = ns.userInfo[NSUnderlyingErrorKey] as? NSError {
        d["underlyingDomain"] = under.domain
        d["underlyingCode"] = under.code
    }
    return d
}

private func attempt(_ s: Sandbox, _ body: () throws -> Void) -> [String: Any] {
    do { try body(); return ["threw": false] } catch { return info(error, s) }
}

private func num(_ v: Any?) -> Int? {
    if let i = v as? Int { return i }
    if let u = v as? UInt64 { return Int(u) }
    if let u = v as? UInt { return Int(u) }
    return nil
}

private func typeName(_ v: Any?) -> String? {
    if let t = v as? FileAttributeType { return t.rawValue }
    return v as? String
}

private func perms(_ s: Sandbox, _ rel: String) -> Int? {
    num((try? fm.attributesOfItem(atPath: s.p(rel)))?[.posixPermissions])
}

private func exact(_ date: Date?) -> Int? { date.map { Int($0.timeIntervalSince1970.rounded()) } }

private func readback(_ s: Sandbox, _ rel: String, _ key: FileAttributeKey) -> [String: Any] {
    guard let attrs = try? fm.attributesOfItem(atPath: s.p(rel)) else { return ["read": false] }
    guard let value = attrs[key] else { return ["read": true, "present": false] }
    var d: [String: Any] = ["read": true, "present": true]
    switch key {
    case .extensionHidden, .busy: d["value"] = value as? Bool
    case .creationDate: d["value"] = exact(value as? Date)
    default: d["value"] = num(value) ?? (value as? UInt32).map { Int($0) }
    }
    return d
}

func probe_Foundation_FileManager_setAttributes_metadata_mode_400(_ r: Recorder) {
    let s = Sandbox("setAttributes_metadata_mode_400")
    defer { s.cleanup() }
    s.write("note.md", "yz")
    try? fm.setAttributes([.posixPermissions: 0o400], ofItemAtPath: s.p("note.md"))
    r.record("mode", perms(s, "note.md"))
    r.record("hide", attempt(s) { try fm.setAttributes([.extensionHidden: true], ofItemAtPath: s.p("note.md")) })
    r.record("hidden", readback(s, "note.md", .extensionHidden))
    r.record("date", attempt(s) { try fm.setAttributes([.creationDate: Date(timeIntervalSince1970: 1_500_000_000)], ofItemAtPath: s.p("note.md")) })
    r.record("created", readback(s, "note.md", .creationDate))
    r.record("show", attempt(s) { try fm.setAttributes([.extensionHidden: false], ofItemAtPath: s.p("note.md")) })
    r.record("shown", readback(s, "note.md", .extensionHidden))
}
