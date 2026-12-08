// SPDX-License-Identifier: Apache-2.0
// R6: the reals written as binary and read back: the shape of each value read (sign of zero through shape's double, NaN as text).
import Foundation
import ProbeKit

/// Lower-case hexadecimal digits of the bytes.
private func hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d {
        s.append(digits[Int(b >> 4)])
        s.append(digits[Int(b & 15)])
    }
    return s
}

/// The name of the XML element the writer gives the value, read from the XML output of a one-element array holding it ("integer", "real", "true", ...), or "throws".
private func kind(_ v: Any) -> String {
    guard let d = try? PropertyListSerialization.data(fromPropertyList: [v], format: .xml, options: 0),
          let s = String(data: d, encoding: .utf8),
          let a = s.range(of: "<array>") else { return "throws" }
    let rest = s[a.upperBound...]
    guard let lt = rest.firstIndex(of: "<") else { return "none" }
    var name = ""
    for c in rest[rest.index(after: lt)...] {
        if c == ">" || c == "/" || c == " " { break }
        name.append(c)
    }
    return name
}

/// A recordable picture of a value read: its kind and content, nested for arrays and dictionaries; a number carries the XML element it is written as.
private func shape(_ v: Any) -> Any {
    if let s = v as? String { return ["string": s] }
    if let d = v as? Data { return ["data": hex(d)] }
    if let t = v as? Date { return ["date": t.timeIntervalSinceReferenceDate] }
    if let a = v as? [Any] { return ["array": a.map(shape)] }
    if let m = v as? [String: Any] {
        var o: [String: Any] = [:]
        for (k, x) in m { o[k] = shape(x) }
        return ["dict": o]
    }
    if let n = v as? NSNumber { return ["number": kind(n), "int64": n.int64Value, "double": n.doubleValue] }
    return ["other": true]
}

/// Writes the value in the format and reads it back: the value read, or nil when either step threw.
private func roundTrip(_ v: Any, _ format: PropertyListSerialization.PropertyListFormat) -> Any? {
    guard let d = try? PropertyListSerialization.data(fromPropertyList: v, format: format, options: 0) else { return nil }
    return try? PropertyListSerialization.propertyList(from: d, options: [], format: nil)
}

func probe_Foundation_PropertyList_r6_round_trip_reals_binary(_ r: Recorder) {
    let values: [Any] = [0.0, -0.0, 1.0, -1.5, 0.1, 100.0, 1e15, 1e16, 1e17, 1e21, 1e-4, 1e-5, 1e-7, Double.pi, Double.greatestFiniteMagnitude, Double.leastNonzeroMagnitude, Double.leastNormalMagnitude, 123456789.123456789, Float(0.1), Float(16777216)]
    let back = roundTrip(values, .binary) as? [Any]
    r.record("ok", back != nil)
    r.record("count", back?.count)
    r.record("values", back.map { $0.map(shape) })
    if let back {
        r.record("signs_minus", back.map { (($0 as? NSNumber)?.doubleValue).map { $0.sign == .minus } ?? false })
    }
}
