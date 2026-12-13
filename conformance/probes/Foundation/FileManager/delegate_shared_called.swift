// SPDX-License-Identifier: Apache-2.0
// B2/B5: the shared instance asks a delegate set on it, and stops once it is cleared.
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

private class DelBase: NSObject, @unchecked Sendable {
    let s: Sandbox
    var log: [String] = []
    var deny: Set<String> = []
    var proceed = false
    init(_ s: Sandbox) { self.s = s }
    func ask(_ tag: String, _ method: String, _ a: String, _ b: String? = nil) -> Bool {
        let key = s.rel(a)
        log.append(b == nil ? "\(tag)\(method) \(key)" : "\(tag)\(method) \(key) -> \(s.rel(b!))")
        return !deny.contains(key)
    }
    func err(_ tag: String, _ method: String, _ e: Error, _ a: String, _ b: String? = nil) -> Bool {
        let code = (e as NSError).code
        log.append(b == nil ? "\(tag)\(method) \(code) \(s.rel(a))" : "\(tag)\(method) \(code) \(s.rel(a)) -> \(s.rel(b!))")
        return proceed
    }
}

private final class DelURL: DelBase, FileManagerDelegate {
    func fileManager(_ f: FileManager, shouldRemoveItemAt u: URL) -> Bool { ask("", "remove", u.path) }
    func fileManager(_ f: FileManager, shouldCopyItemAt a: URL, to b: URL) -> Bool { ask("", "copy", a.path, b.path) }
    func fileManager(_ f: FileManager, shouldMoveItemAt a: URL, to b: URL) -> Bool { ask("", "move", a.path, b.path) }
    func fileManager(_ f: FileManager, shouldLinkItemAt a: URL, to b: URL) -> Bool { ask("", "link", a.path, b.path) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, removingItemAt u: URL) -> Bool { err("", "removeError", e, u.path) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, copyingItemAt a: URL, to b: URL) -> Bool { err("", "copyError", e, a.path, b.path) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, movingItemAt a: URL, to b: URL) -> Bool { err("", "moveError", e, a.path, b.path) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, linkingItemAt a: URL, to b: URL) -> Bool { err("", "linkError", e, a.path, b.path) }
}

private final class DelPath: DelBase, FileManagerDelegate {
    func fileManager(_ f: FileManager, shouldRemoveItemAtPath p: String) -> Bool { ask("", "remove", p) }
    func fileManager(_ f: FileManager, shouldCopyItemAtPath a: String, toPath b: String) -> Bool { ask("", "copy", a, b) }
    func fileManager(_ f: FileManager, shouldMoveItemAtPath a: String, toPath b: String) -> Bool { ask("", "move", a, b) }
    func fileManager(_ f: FileManager, shouldLinkItemAtPath a: String, toPath b: String) -> Bool { ask("", "link", a, b) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, removingItemAtPath p: String) -> Bool { err("", "removeError", e, p) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, copyingItemAtPath a: String, toPath b: String) -> Bool { err("", "copyError", e, a, b) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, movingItemAtPath a: String, toPath b: String) -> Bool { err("", "moveError", e, a, b) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, linkingItemAtPath a: String, toPath b: String) -> Bool { err("", "linkError", e, a, b) }
}

private final class DelBoth: DelBase, FileManagerDelegate {
    func fileManager(_ f: FileManager, shouldRemoveItemAt u: URL) -> Bool { ask("U:", "remove", u.path) }
    func fileManager(_ f: FileManager, shouldCopyItemAt a: URL, to b: URL) -> Bool { ask("U:", "copy", a.path, b.path) }
    func fileManager(_ f: FileManager, shouldMoveItemAt a: URL, to b: URL) -> Bool { ask("U:", "move", a.path, b.path) }
    func fileManager(_ f: FileManager, shouldLinkItemAt a: URL, to b: URL) -> Bool { ask("U:", "link", a.path, b.path) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, removingItemAt u: URL) -> Bool { err("U:", "removeError", e, u.path) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, copyingItemAt a: URL, to b: URL) -> Bool { err("U:", "copyError", e, a.path, b.path) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, movingItemAt a: URL, to b: URL) -> Bool { err("U:", "moveError", e, a.path, b.path) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, linkingItemAt a: URL, to b: URL) -> Bool { err("U:", "linkError", e, a.path, b.path) }

    func fileManager(_ f: FileManager, shouldRemoveItemAtPath p: String) -> Bool { ask("P:", "remove", p) }
    func fileManager(_ f: FileManager, shouldCopyItemAtPath a: String, toPath b: String) -> Bool { ask("P:", "copy", a, b) }
    func fileManager(_ f: FileManager, shouldMoveItemAtPath a: String, toPath b: String) -> Bool { ask("P:", "move", a, b) }
    func fileManager(_ f: FileManager, shouldLinkItemAtPath a: String, toPath b: String) -> Bool { ask("P:", "link", a, b) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, removingItemAtPath p: String) -> Bool { err("P:", "removeError", e, p) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, copyingItemAtPath a: String, toPath b: String) -> Bool { err("P:", "copyError", e, a, b) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, movingItemAtPath a: String, toPath b: String) -> Bool { err("P:", "moveError", e, a, b) }
    func fileManager(_ f: FileManager, shouldProceedAfterError e: Error, linkingItemAtPath a: String, toPath b: String) -> Bool { err("P:", "linkError", e, a, b) }
}

func probe_Foundation_FileManager_delegate_shared_called(_ r: Recorder) {
    let s = Sandbox("delegate_shared_called")
    defer { s.cleanup() }
    s.write("one", "1")
    s.write("two", "2")
    let d = DelPath(s)
    defer { FileManager.default.delegate = nil }
    FileManager.default.delegate = d
    r.record("first", attempt(s) { try FileManager.default.removeItem(atPath: s.p("one")) })
    r.record("setLog", d.log)
    d.log = []
    FileManager.default.delegate = nil
    r.record("second", attempt(s) { try FileManager.default.removeItem(atPath: s.p("two")) })
    r.record("clearedLog", d.log)
    r.record("left", s.list())
    withExtendedLifetime(d) {}
}
