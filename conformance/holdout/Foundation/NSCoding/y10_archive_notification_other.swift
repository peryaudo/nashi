// SPDX-License-Identifier: Apache-2.0
// Y10: the fields of the archive of one notification as PropertyListSerialization reads them.
// Holdout twin: other inputs.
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
    if let d = v as? Data { return ["data": [UInt8](d).map { Int($0) }] }
    if let d = v as? [String: Any] {
        var out: [String: Any] = [:]
        for (k, x) in d { out[k] = describe(x) }
        return ["dict": out]
    }
    if let a = v as? [Any] { return a.map { describe($0) } }
    if let n = v as? NSNumber { return n.doubleValue }
    return "<ref>"
}

func probe_Foundation_NSCoding_y10_archive_notification_other(_ r: Recorder) {
    let root: NSObject = NSNotification(name: Notification.Name("probe.m"), object: nil, userInfo: ["q": 2])
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: false)
    } catch {
        r.record("archive_error", errorInfo(error))
        return
    }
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
    r.record("top", describe(top["$top"] ?? "<nil>"))
}
