// SPDX-License-Identifier: Apache-2.0
// A4: as the public probe a4_int_and_object_plist, with an Int of 70000 under "m" and the NSString
// "t" under "p".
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

func probe_Foundation_NSCoding_a4_int_and_object_plist_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(Int(70000), forKey: "m")
    archiver.encode(NSString(string: "t"), forKey: "p")
    archiver.finishEncoding()
    let data = archiver.encodedData
    r.record("archive", archiveSummary(data))
    let top = topScope(data)
    r.record("top_m_as_number", (top?["m"] as? NSNumber)?.intValue)
    r.record("top_p_as_number", (top?["p"] as? NSNumber)?.intValue)
    r.record("top_p_as_string", top?["p"] as? String)
}
