// SPDX-License-Identifier: Apache-2.0
// Package classification of document and system suffixes from the system package-type family (bundles, documents, libraries, plug-ins).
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

func probe_Foundation_FileManager_enumerator_url_package_suffixes_wide(_ r: Recorder) {
    let s = Sandbox("enumerator_url_package_suffixes_wide")
    defer { s.cleanup() }
    let names = ["x0.xcworkspace", "x1.xcassets", "x2.xcdatamodeld", "x3.xcdatamodel", "x4.xcappdata", "x5.xcarchive", "x6.xctest", "x7.ipa", "x8.playground", "x9.swiftpm", "x10.docx", "x11.pptx", "x12.xlsx", "x13.pages-tef", "x14.download", "x15.rtfd", "x16.sdef", "x17.osax", "x18.component", "x19.vst", "x20.vst3", "x21.dylib", "x22.framework", "x23.dSYM", "x24.lproj", "x25.iconset", "x26.icns", "x27.imageset", "x28.appiconset", "x29.car", "x30.aaplcatalog", "x31.tbd", "x32.musiclibrary", "x33.tvlibrary", "x34.aplibrary", "x35.fcpbundle", "x36.imovielibrary", "x37.logicx", "x38.band", "x39.gcx", "x40.hfs", "x41.dmg", "x42.webarchive", "x43.safariextz", "x44.qtz", "x45.terminal", "x46.amlib", "x47.ichat"]
    for n in names { s.mkdir("t/" + n); s.write("t/" + n + "/inner", "x") }
    let en = fm.enumerator(at: s.u("t"), includingPropertiesForKeys: nil, options: [.skipsPackageDescendants], errorHandler: nil)
    var got = Set<String>()
    while let u = en?.nextObject() as? URL {
        let rel = s.rel(u.path)
        got.insert(rel.hasPrefix("t/") ? String(rel.dropFirst(2)) : rel)
    }
    for n in names { r.record("descends_" + n, got.contains(n + "/inner")) }
    r.record("dirs_listed", names.filter { got.contains($0) }.count)
}
