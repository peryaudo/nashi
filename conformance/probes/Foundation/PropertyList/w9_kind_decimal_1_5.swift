// SPDX-License-Identifier: Apache-2.0
// W9: which kind NSDecimalNumber(string: "1.5") is written as: the XML element and the whole binary output of it as the root.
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

/// The XML output for a one-element array holding the value, and the line of that element without its indentation, or nil when the write threw.
private func element(_ v: Any) -> String? {
    guard let d = try? PropertyListSerialization.data(fromPropertyList: [v], format: .xml, options: 0),
          let s = String(data: d, encoding: .utf8) else { return nil }
    let lines = s.components(separatedBy: "\n")
    guard let i = lines.firstIndex(of: "<array>"), i + 1 < lines.count else { return nil }
    var line = lines[i + 1]
    while line.hasPrefix("\t") { line.removeFirst() }
    return line
}

func probe_Foundation_PropertyList_w9_kind_decimal_1_5(_ r: Recorder) {
    let v: Any = NSDecimalNumber(string: "1.5")
    r.record("xml_element", element(v))
    noteWrite(r, "binary_", v, .binary)
}
