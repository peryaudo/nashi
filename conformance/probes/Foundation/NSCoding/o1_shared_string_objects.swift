// SPDX-License-Identifier: Apache-2.0
// O1: the string elements of $objects of an archive whose root NSMutableArray holds one
// NSMutableString twice.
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

func probe_Foundation_NSCoding_o1_shared_string_objects(_ r: Recorder) {
    let shared = NSMutableString(string: "twice")
    let root = NSMutableArray(array: [shared, shared])
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    r.record("archive", archiveSummary(data))
}
