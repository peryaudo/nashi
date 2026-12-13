// SPDX-License-Identifier: Apache-2.0
// Y10b: encodeEncodable(-3, forKey: "n") on an archiver from init(requiringSecureCoding: false), read as a property list.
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

func probe_Foundation_NSCoding_y10b_archive_scalar_negative(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    var threw = false
    do {
        try archiver.encodeEncodable(-3, forKey: "n")
    } catch {
        threw = true
    }
    archiver.finishEncoding()
    r.record("encode_threw", threw)
    recordArchive(r, archiver.encodedData)
}
