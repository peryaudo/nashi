// SPDX-License-Identifier: Apache-2.0
// Y10: the specifiers of two custom dimensions with the same symbol and different linear converters.
import Foundation
import ProbeKit

final class NSCy10_Custom: Dimension, @unchecked Sendable {}

private func describe(_ v: Any) -> Any {
    if let s = v as? String {
        if s.hasSuffix(".NSCy10_Custom") { return "<module>.NSCy10_Custom" }
        return s
    }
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

func probe_Foundation_NSCoding_y10_archive_custom_converters(_ r: Recorder) {
    for (label, coefficient) in [("a", 1.0), ("b", 4.0)] {
        let unit = NSCy10_Custom(symbol: "q", converter: UnitConverterLinear(coefficient: coefficient))
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: NSMeasurement(doubleValue: 1.5, unit: unit), requiringSecureCoding: false) else {
            r.record(label + "_archived", false)
            continue
        }
        var format = PropertyListSerialization.PropertyListFormat.xml
        guard let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format) as? [String: Any] else {
            r.record(label + "_read", false)
            continue
        }
        r.record(label + "_objects", ((top["$objects"] as? [Any]) ?? []).map { describe($0) })
    }
}
