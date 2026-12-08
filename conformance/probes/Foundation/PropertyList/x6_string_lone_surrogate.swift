// SPDX-License-Identifier: Apache-2.0
// X6: a character XML 1.0 does not allow (lone_surrogate) in a string value: the output and what reading it back gives as UTF-16 units.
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

func probe_Foundation_PropertyList_x6_string_lone_surrogate(_ r: Recorder) {
    let s: Any = NSString(characters: [unichar(0x61), unichar(0xD800), unichar(0x62)], length: 3)
    do {
        let d = try PropertyListSerialization.data(fromPropertyList: [s], format: .xml, options: 0)
        r.record("threw", false)
        r.record("hex", hex(d))
        let back = try? PropertyListSerialization.propertyList(from: d, options: [], format: nil)
        r.record("read_back_ok", back != nil)
        if let ns = (back as? [Any])?.first.flatMap({ $0 as? NSString }) {
            r.record("read_back_units", (0..<ns.length).map { Int(ns.character(at: $0)) })
        } else {
            r.record("read_back_units", nil)
        }
    } catch {
        r.record("threw", true)
        noteError(r, "error_", error)
    }
}
