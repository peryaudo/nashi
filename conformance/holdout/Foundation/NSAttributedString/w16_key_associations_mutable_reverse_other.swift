// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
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

private func recordArchiveAssociations(_ original: NSAttributedString, _ r: Recorder) {
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
        guard let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                as? [String: Any],
              let top = plist["$top"] as? [String: Any],
              let objects = plist["$objects"] as? [Any] else {
            r.record("archive", ["status": "missing archive table"])
            return
        }

        func resolve(_ reference: Any?) -> Any? {
            guard let index = reference.flatMap(archiveReference), objects.indices.contains(index)
            else { return nil }
            return objects[index]
        }

        guard let root = resolve(top["root"]) as? [String: Any],
              let attributes = resolve(root["NSAttributes"]) as? [String: Any],
              let keys = attributes["NS.keys"] as? [Any],
              let values = attributes["NS.objects"] as? [Any],
              keys.count == values.count else {
            r.record("archive", ["status": "missing parallel attribute arrays"])
            return
        }

        // Pair references at their emitted positions before sorting by the resolved key.
        var associations: [String: Int] = [:]
        for (keyReference, valueReference) in zip(keys, values) {
            guard let key = resolve(keyReference) as? String,
                  let value = resolve(valueReference) as? NSNumber else {
                r.record("archive", ["status": "unresolved attribute pair"])
                return
            }
            guard associations.updateValue(value.intValue, forKey: key) == nil else {
                r.record("archive", ["status": "duplicate attribute key"])
                return
            }
        }
        let pairs = associations.keys.sorted().map { key in
            ["key": key, "value": associations[key]!] as [String: Any]
        }
        r.record("archive", ["associations": pairs])
    } catch {
        r.record("archive", archiveError(error))
    }
}

func probe_Foundation_NSAttributedString_w16_key_associations_mutable_reverse_other(_ r: Recorder) {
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
    recordArchiveAssociations(original, r)
}
