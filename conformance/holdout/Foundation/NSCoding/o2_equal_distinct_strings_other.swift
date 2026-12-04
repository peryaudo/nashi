// SPDX-License-Identifier: Apache-2.0
// O2: as the public probe o2_equal_distinct_strings, with the contents "twin": whether the
// decoded elements are ===, and the string elements of $objects.
import Foundation
import ProbeKit

private func formatName(_ format: PropertyListSerialization.PropertyListFormat) -> String {
    switch format {
    case .openStep: return "openStep"
    case .xml: return "xml"
    case .binary: return "binary"
    @unknown default: return "other"
    }
}

/// What "Archives as values" of the memo records of an archive: never its private UID objects.
private func archiveSummary(_ data: Data) -> [String: Any] {
    var format = PropertyListSerialization.PropertyListFormat.xml
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format),
          let top = plist as? [String: Any] else {
        return ["readable": false]
    }
    let objects = top["$objects"] as? [Any]
    let topScope = top["$top"] as? [String: Any]
    return [
        "readable": true,
        "format": formatName(format),
        "keys": top.keys.sorted(),
        "archiver": (top["$archiver"] as? String) as Any,
        "version": (top["$version"] as? NSNumber)?.intValue as Any,
        "top_keys": (topScope?.keys.sorted()) as Any,
        "objects_count": (objects?.count) as Any,
        "object_strings": (objects?.compactMap { $0 as? String }) as Any,
    ]
}

func probe_Foundation_NSCoding_o2_equal_distinct_strings_other(_ r: Recorder) {
    let first = NSMutableString(string: "twin")
    let second = NSMutableString(string: "twin")
    let root = NSMutableArray(array: [first, second])
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    r.record("archive", archiveSummary(data))
    let decoded = (try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, NSString.self] as [AnyClass], from: data)) as? NSArray
    r.record("count", decoded?.count)
    if let decoded = decoded, decoded.count == 2 {
        r.record("identical", (decoded[0] as AnyObject) === (decoded[1] as AnyObject))
    }
}
