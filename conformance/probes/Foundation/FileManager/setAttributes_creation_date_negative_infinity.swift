// SPDX-License-Identifier: Apache-2.0
// U36: a creation date of negative infinity set on a writable file.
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

// A date as a JSON value: never converts a non-finite number to Int, and never records a
// time taken from the clock.
private func dateState(_ s: Sandbox, _ rel: String) -> Any {
    guard let attrs = try? fm.attributesOfItem(atPath: s.p(rel)) else { return "unreadable" }
    guard let date = attrs[.creationDate] as? Date else { return "absent" }
    let t = date.timeIntervalSince1970
    if t.isNaN { return "nan" }
    if t.isInfinite { return t > 0 ? "positiveInfinity" : "negativeInfinity" }
    if t > 1_500_000_000 && t < 4_000_000_000 { return "clockRange" }
    if abs(t) >= 1e18 { return t > 0 ? "hugePositive" : "hugeNegative" }
    return Int(t.rounded())
}

func probe_Foundation_FileManager_setAttributes_creation_date_negative_infinity(_ r: Recorder) {
    let s = Sandbox("setAttributes_creation_date_negative_infinity")
    defer { s.cleanup() }
    s.write("f.txt", "x")
    r.record("seed", attempt(s) { try fm.setAttributes([.creationDate: Date(timeIntervalSince1970: 1_000_000_000)], ofItemAtPath: s.p("f.txt")) })
    r.record("before", dateState(s, "f.txt"))
    r.record("result", attempt(s) { try fm.setAttributes([.creationDate: Date(timeIntervalSince1970: -Double.infinity)], ofItemAtPath: s.p("f.txt")) })
    r.record("after", dateState(s, "f.txt"))
}
