// SPDX-License-Identifier: Apache-2.0
// Declared encoding ISO-8859-2 and the byte 0xA5 as the whole string: the scalars read, or the error.
import Foundation
import ProbeKit

/// An XML document declaring the encoding, holding one string of the byte.
private func doc(_ enc: String, _ b: UInt8) -> Data {
    var d = Data(("<?xml version=\"1.0\" encoding=\"" + enc + "\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\">\n<string>").utf8)
    d.append(b)
    d.append(contentsOf: Data("</string>\n</plist>\n".utf8))
    return d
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

func probe_Foundation_PropertyList_s16_latin2_byte_a5(_ r: Recorder) {
    var f: PropertyListSerialization.PropertyListFormat = .binary
    do {
        let v = try PropertyListSerialization.propertyList(from: doc("ISO-8859-2", 0xA5), options: [], format: &f)
        r.record("threw", false)
        r.record("scalars", (v as? String).map { $0.unicodeScalars.map { Int($0.value) } })
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("code", e.code)
        r.record("debug_description", (e.userInfo[NSDebugDescriptionErrorKey] as? String).map(scrub))
    }
    r.record("format_raw", Int(f.rawValue))
}
