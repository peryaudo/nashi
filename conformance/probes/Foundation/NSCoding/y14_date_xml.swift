// SPDX-License-Identifier: Apache-2.0
// Y14: the archive of Date(timeIntervalSinceReferenceDate: 12345.5), xml format.
import Foundation
import ProbeKit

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

func probe_Foundation_NSCoding_y14_date_xml(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(Date(timeIntervalSinceReferenceDate: 12345.5) as NSDate, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    let data = archiver.encodedData
    recordArchive(r, data)
}
