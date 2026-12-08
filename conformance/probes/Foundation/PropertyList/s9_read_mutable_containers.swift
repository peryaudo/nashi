// SPDX-License-Identifier: Apache-2.0
// S9: propertyList(with:) with mutableContainers: whether the root and nested array can take an element.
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

/// The UTF-8 bytes of a string.
private func utf8(_ s: String) -> Data { Data(s.utf8) }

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

func probe_Foundation_PropertyList_s9_read_mutable_containers(_ r: Recorder) {
    let s = InputStream(data: utf8("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\">\n<dict>\n\t<key>a</key>\n\t<array>\n\t\t<string>x</string>\n\t</array>\n\t<key>d</key>\n\t<dict>\n\t\t<key>k</key>\n\t\t<string>v</string>\n\t</dict>\n\t<key>s</key>\n\t<string>str</string>\n\t<key>x</key>\n\t<data>\n\tAQI=\n\t</data>\n</dict>\n</plist>\n"))
    s.open()
    let v = try? PropertyListSerialization.propertyList(with: s, options: .mutableContainers, format: nil)
    s.close()
    guard let root = v as? NSMutableDictionary else {
        r.record("root_mutable_cast", false)
        return
    }
    r.record("root_mutable_cast", true)
    root.setObject("n", forKey: "new" as NSString)
    r.record("root_count", root.count)
    if let a = root.object(forKey: "a") as? NSMutableArray {
        a.add("y")
        r.record("array_count", a.count)
    } else {
        r.record("array_count", nil)
    }
}
