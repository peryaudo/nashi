// SPDX-License-Identifier: Apache-2.0
// A8: the property list of the deprecated archivedData(withRootObject:) of an NSString, and
// whether its bytes equal those of the class method that throws.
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

func probe_Foundation_NSCoding_a8_deprecated_root_key_plist(_ r: Recorder) {
    let old = NSKeyedArchiver.archivedData(withRootObject: NSString(string: "abc"))
    let new = (try? NSKeyedArchiver.archivedData(withRootObject: NSString(string: "abc"), requiringSecureCoding: true)) ?? Data()
    r.record("archive", archiveSummary(old))
    r.record("equals_secure_archive", old == new)
}
