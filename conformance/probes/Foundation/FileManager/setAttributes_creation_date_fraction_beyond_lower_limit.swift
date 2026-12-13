// SPDX-License-Identifier: Apache-2.0
// U38: the fraction of a second read back for a creation date near a limit.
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

// The readback minus the whole second `limit` since 1970, in microseconds, as an integer,
// so that the comparison is exact.
private func microseconds(_ s: Sandbox, _ rel: String, past limit: Double) -> Any {
    guard let attrs = try? fm.attributesOfItem(atPath: s.p(rel)) else { return "unreadable" }
    guard let date = attrs[.creationDate] as? Date else { return "absent" }
    let offset = date.timeIntervalSinceReferenceDate - (limit - Date.timeIntervalBetween1970AndReferenceDate)
    guard offset.isFinite, abs(offset) < 10 else { return "outsideWindow" }
    return Int((offset * 1_000_000).rounded())
}

func probe_Foundation_FileManager_setAttributes_creation_date_fraction_beyond_lower_limit(_ r: Recorder) {
    let s = Sandbox("setAttributes_creation_date_fraction_beyond_lower_limit")
    defer { s.cleanup() }
    s.write("f.txt", "x")
    r.record("seed", attempt(s) { try fm.setAttributes([.creationDate: Date(timeIntervalSince1970: 1_000_000_000)], ofItemAtPath: s.p("f.txt")) })
    r.record("before", dateState(s, "f.txt"))
    r.record("result", attempt(s) { try fm.setAttributes([.creationDate: Date(timeIntervalSince1970: -9_223_372_036.9375)], ofItemAtPath: s.p("f.txt")) })
    r.record("microsecondsPastLimit", microseconds(s, "f.txt", past: -9_223_372_036))
}
