// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

private func archiveNumber(_ number: NSNumber) -> [String: String] {
    ["kind": "number", "objCType": String(cString: number.objCType), "value": number.stringValue]
}

// Use the UID payload only. The property list's displayed UID also includes a transient address.
private func archiveReference(_ value: Any) -> Int? {
    if let dictionary = value as? [String: Any], dictionary.count == 1,
       let index = dictionary["CF$UID"] as? NSNumber {
        return index.intValue
    }
    guard !(value is String), !(value is NSNumber), !(value is Data),
          !(value is [Any]), !(value is [String: Any]), !(value is Date) else { return nil }
    let description = String(describing: value)
    guard let field = description.range(of: "value = ") else { return nil }
    return Int(description[field.upperBound...].prefix { $0.isASCII && $0.isNumber })
}

private func archiveValue(_ value: Any) -> [String: Any] {
    if let string = value as? String { return ["kind": "string", "value": string] }
    if let number = value as? NSNumber { return archiveNumber(number) }
    if let data = value as? Data { return ["kind": "data", "bytes": data.map(Int.init)] }
    if let date = value as? Date {
        return ["kind": "date", "seconds": date.timeIntervalSinceReferenceDate]
    }
    if let index = archiveReference(value) { return ["kind": "reference", "index": index] }
    if let dictionary = value as? [String: Any] {
        return ["kind": "dictionary", "entries": dictionary.keys.sorted().map { key in
            ["key": key, "value": archiveValue(dictionary[key]!)]
        }]
    }
    if let array = value as? [Any] {
        return ["kind": "array", "count": array.count, "values": array.map(archiveValue)]
    }
    return ["kind": "unrecognized"]
}

private func recordArchive(_ original: NSAttributedString, secure: Bool, key: String, _ r: Recorder) {
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: secure)
        guard let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                as? [String: Any],
              let top = plist["$top"] as? [String: Any],
              let objects = plist["$objects"] as? [Any] else {
            r.record(key, ["status": "missing archive table"])
            return
        }
        var fields: [[String: Any]] = []
        if let root = top["root"].flatMap(archiveReference), objects.indices.contains(root),
           let dictionary = objects[root] as? [String: Any] {
            fields = dictionary.keys.sorted().map { key in
                let value = dictionary[key]!
                var field: [String: Any] = ["key": key, "value": archiveValue(value)]
                if let index = archiveReference(value), objects.indices.contains(index) {
                    field["target"] = archiveValue(objects[index])
                }
                return field
            }
        }
        r.record(key, ["top": archiveValue(top), "count": objects.count,
                       "objects": objects.map(archiveValue), "rootFields": fields] as [String: Any])
    } catch {
        r.record(key, archiveError(error))
    }
}

// Keep the archive's reference arrays and object table in their emitted order.
func probe_Foundation_NSAttributedString_w16_key_order_mutable_reverse_other(_ r: Recorder) {
    let entries = [
        ("w.\u{10400}", 66),
        ("w.\u{E100}", 55),
        ("w.y", 44),
    ]
    var attributes: [NSAttributedString.Key: Any] = [:]
    for (key, value) in entries {
        attributes[NSAttributedString.Key(key)] = value
    }
    let original = NSMutableAttributedString(string: "moss", attributes: attributes)
    recordArchive(original, secure: false, key: "archive", r)
}
