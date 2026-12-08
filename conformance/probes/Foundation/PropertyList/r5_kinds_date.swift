// SPDX-License-Identifier: Apache-2.0
// R5: what a value read (date) casts to and its kind, from XML and from binary input.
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

/// The bytes the hexadecimal digits spell; any other character is skipped.
private func unhex(_ s: String) -> Data {
    var out: [UInt8] = []
    var high: UInt8? = nil
    for c in s.unicodeScalars {
        let v: UInt8
        switch c.value {
        case 48...57: v = UInt8(c.value - 48)
        case 97...102: v = UInt8(c.value - 87)
        default: continue
        }
        if let h = high {
            out.append(h << 4 | v)
            high = nil
        } else {
            high = v
        }
    }
    return Data(out)
}

/// The UTF-8 bytes of a string.
private func utf8(_ s: String) -> Data { Data(s.utf8) }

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

func probe_Foundation_PropertyList_r5_kinds_date(_ r: Recorder) {
    func note(_ p: String, _ d: Data) {
        let v = (try? PropertyListSerialization.propertyList(from: d, options: [], format: nil)) as? [Any]
        r.record(p + "ok", v != nil)
        guard let x = v?.first else { return }
        r.record(p + "as_int", x as? Int)
        r.record(p + "as_double", x as? Double)
        r.record(p + "as_bool", x as? Bool)
        r.record(p + "as_string", x as? String)
        r.record(p + "as_date", (x as? Date)?.timeIntervalSinceReferenceDate)
        r.record(p + "as_data", (x as? Data).map(hex))
        r.record(p + "kind", kind(x))
    }
    note("xml_", utf8("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\">\n<array>\n\t<date>2001-01-01T00:00:10Z</date>\n</array>\n</plist>\n"))
    note("binary_", unhex("62706c6973743030a101334024000000000000080a0000000000000101000000000000000200000000000000000000000000000013"))
}
