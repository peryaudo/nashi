// SPDX-License-Identifier: Apache-2.0
// A4: the property list of an archive holding a keyed Int and a keyed NSString, and the $top
// values that are numbers.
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

/// The dictionary under `$top` of an archive, or nil.
private func topScope(_ data: Data) -> [String: Any]? {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return nil }
    return top["$top"] as? [String: Any]
}

func probe_Foundation_NSCoding_a4_int_and_object_plist(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(Int(7), forKey: "n")
    archiver.encode(NSString(string: "s"), forKey: "o")
    archiver.finishEncoding()
    let data = archiver.encodedData

    r.record("archive", archiveSummary(data))
    let top = topScope(data)
    r.record("top_n_as_number", (top?["n"] as? NSNumber)?.intValue)
    r.record("top_o_as_number", (top?["o"] as? NSNumber)?.intValue)
    r.record("top_o_as_string", top?["o"] as? String)
}
