// SPDX-License-Identifier: Apache-2.0
// S7: as the public probe s7_plist_dictionary, with an array ["q", 2.5, true] under the key.
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// A decoded property-list value as JSON: strings, numbers (as Int or Double by objCType),
/// arrays and dictionaries of these; anything else as "other".
private func plainValue(_ value: Any?) -> Any {
    guard let value = value else { return Optional<Int>.none as Any }
    if let s = value as? NSString { return s as String }
    if let n = value as? NSNumber {
        let type = String(cString: n.objCType)
        return (type == "d" || type == "f") ? n.doubleValue as Any : n.int64Value as Any
    }
    if let a = value as? NSArray { return a.map { plainValue($0) } }
    if let d = value as? NSDictionary {
        var out: [String: Any] = [:]
        for (k, v) in d { out["\(k)"] = plainValue(v) }
        return out
    }
    return "other"
}

func probe_Foundation_NSCoding_s7_plist_dictionary_other(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(["q", 2.5, true] as NSArray, forKey: "l") }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("value", plainValue(u.decodePropertyList(forKey: "l")))
    r.record("error", errorInfo(u.error))
}
