// SPDX-License-Identifier: Apache-2.0
// W6: writing a root that is no container (Date(timeIntervalSinceReferenceDate: 1000)) as binary: success or a throw, and what reading it back gives.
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

/// Writes the value in the format; records whether it threw, and the output (XML as UTF-8 text, binary as hexadecimal digits) or the error.
private func noteWrite(_ r: Recorder, _ p: String, _ v: Any, _ format: PropertyListSerialization.PropertyListFormat, options: Int = 0) {
    do {
        let d = try PropertyListSerialization.data(fromPropertyList: v, format: format, options: options)
        r.record(p + "threw", false)
        if format == .binary {
            r.record(p + "hex", hex(d))
        } else {
            r.record(p + "text", String(data: d, encoding: .utf8))
        }
    } catch {
        r.record(p + "threw", true)
        noteError(r, p + "error_", error)
    }
}

/// Writes the value in the format and reads it back: the value read, or nil when either step threw.
private func roundTrip(_ v: Any, _ format: PropertyListSerialization.PropertyListFormat) -> Any? {
    guard let d = try? PropertyListSerialization.data(fromPropertyList: v, format: format, options: 0) else { return nil }
    return try? PropertyListSerialization.propertyList(from: d, options: [], format: nil)
}

func probe_Foundation_PropertyList_w6_root_date_binary(_ r: Recorder) {
    noteWrite(r, "", Date(timeIntervalSinceReferenceDate: 1000), .binary)
    r.record("read_back", roundTrip(Date(timeIntervalSinceReferenceDate: 1000), .binary).map(shape))
}
