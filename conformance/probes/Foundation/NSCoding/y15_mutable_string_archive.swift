// SPDX-License-Identifier: Apache-2.0
// Y15: an application subclass of NSMutableString archived as the root with setClassName giving it a fixed name.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// A property-list value as a JSON-able description.
private func describe(_ v: Any) -> Any {
    if let s = v as? String { return s }
    if let d = v as? Data { return ["data": [UInt8](d).map { Int($0) }, "prefix": String(decoding: d.prefix(8), as: UTF8.self)] }
    if let d = v as? Date { return ["date": d.timeIntervalSinceReferenceDate] }
    if let d = v as? [String: Any] {
        var out: [String: Any] = [:]
        for (k, x) in d { out[k] = describe(x) }
        return ["dict": out]
    }
    if let a = v as? [Any] { return a.map { describe($0) } }
    if let n = v as? NSNumber { return n.doubleValue }
    return "<ref>"
}

/// Records the format, keys and objects of an archive read as a property list.
private func recordArchive(_ r: Recorder, _ data: Data) {
    var format = PropertyListSerialization.PropertyListFormat.xml
    guard let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format) as? [String: Any] else {
        r.record("read", false)
        return
    }
    r.record("read", true)
    switch format {
    case .xml: r.record("format", "xml")
    case .binary: r.record("format", "binary")
    default: r.record("format", "openStep")
    }
    r.record("top_keys", top.keys.sorted())
    r.record("archiver", top["$archiver"] as? String)
    r.record("version", (top["$version"] as? NSNumber)?.intValue)
    let objects = (top["$objects"] as? [Any]) ?? []
    r.record("objects_count", objects.count)
    r.record("objects", objects.map { describe($0) })
    let topDict = (top["$top"] as? [String: Any]) ?? [:]
    r.record("top_dict_keys", topDict.keys.sorted())
    r.record("top", describe(top["$top"] ?? "<nil>"))
}
final class NSC_y15_mutable_string_ArchSub: NSMutableString {
    var store: String = ""
    override var length: Int { store.utf16.count }
    override func character(at index: Int) -> unichar { Array(store.utf16)[index] }
    override func replaceCharacters(in range: NSRange, with aString: String) {
        let units = Array(store.utf16)
        let head = String(decoding: units[0..<range.location], as: UTF16.self)
        let tail = String(decoding: units[(range.location + range.length)...], as: UTF16.self)
        store = head + aString + tail
    }
}

func probe_Foundation_NSCoding_y15_mutable_string_archive(_ r: Recorder) {
    let o = NSC_y15_mutable_string_ArchSub()
    o.store = "abc"
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y15.mutable_string.Sub", for: type(of: o))
    archiver.encode(o, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    recordArchive(r, archiver.encodedData)
}
