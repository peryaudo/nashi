// SPDX-License-Identifier: Apache-2.0
// S9: propertyList(with:) from an opened stream over a binary dictionary: the value and format against propertyList(from:).
import Foundation
import ProbeKit

/// Reads from a stream over the data (opened unless told not to) with the options; records whether it threw, the shape or the error, and the format.
private func noteStreamRead(_ r: Recorder, _ p: String, _ s: InputStream, _ options: PropertyListSerialization.ReadOptions = []) {
    var f = PropertyListSerialization.PropertyListFormat.binary
    do {
        let v = try PropertyListSerialization.propertyList(with: s, options: options, format: &f)
        r.record(p + "threw", false)
        r.record(p + "value", shape(v))
    } catch {
        r.record(p + "threw", true)
        noteError(r, p + "error_", error)
    }
    r.record(p + "format", fname(f))
}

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

/// The text with every run of hexadecimal digits after "0x" replaced by "?", so that no address is recorded.
private func scrub(_ s: String) -> String {
    var out = ""
    let chars = Array(s)
    var i = 0
    while i < chars.count {
        if chars[i] == "0", i + 1 < chars.count, chars[i + 1] == "x", i + 2 < chars.count, chars[i + 2].isHexDigit {
            out += "0x?"
            i += 2
            while i < chars.count, chars[i].isHexDigit { i += 1 }
            continue
        }
        out.append(chars[i])
        i += 1
    }
    return out
}

/// Records an error: its domain and code, which of the five property-list codes it is, the sorted keys of its user info, the debug description (addresses scrubbed) and the localized description.
private func noteError(_ r: Recorder, _ p: String, _ error: Error) {
    let e = error as NSError
    r.record(p + "domain", e.domain)
    r.record(p + "code", e.code)
    r.record(p + "is_read_corrupt", e.code == NSPropertyListReadCorruptError)
    r.record(p + "is_read_unknown_version", e.code == NSPropertyListReadUnknownVersionError)
    r.record(p + "is_read_stream", e.code == NSPropertyListReadStreamError)
    r.record(p + "is_write_stream", e.code == NSPropertyListWriteStreamError)
    r.record(p + "is_write_invalid", e.code == NSPropertyListWriteInvalidError)
    r.record(p + "userinfo_keys", e.userInfo.keys.sorted())
    r.record(p + "debug_description", (e.userInfo[NSDebugDescriptionErrorKey] as? String).map(scrub))
    r.record(p + "localized_description", scrub(e.localizedDescription))
}

/// The name of a format.
private func fname(_ f: PropertyListSerialization.PropertyListFormat) -> String {
    if f == .openStep { return "openStep" }
    if f == .xml { return "xml" }
    if f == .binary { return "binary" }
    return "raw \(f.rawValue)"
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

func probe_Foundation_PropertyList_s9_read_binary_other(_ r: Recorder) {
    let d = unhex("62706c6973743030d10102516b1009080b0d000000000000010100000000000000030000000000000000000000000000000f")
    let s = InputStream(data: d)
    s.open()
    noteStreamRead(r, "stream_", s)
    s.close()
    var f = PropertyListSerialization.PropertyListFormat.binary
    let v = try? PropertyListSerialization.propertyList(from: d, options: [], format: &f)
    r.record("data_value", v.map(shape))
    r.record("data_format", fname(f))
}
