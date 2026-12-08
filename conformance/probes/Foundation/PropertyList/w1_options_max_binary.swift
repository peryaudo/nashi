// SPDX-License-Identifier: Apache-2.0
// W1: writing binary with options Int.max: the same bytes as with options 0, other bytes, or a throw.
import Foundation
import ProbeKit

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

func probe_Foundation_PropertyList_w1_options_max_binary(_ r: Recorder) {
    let v: Any = ["k": "v", "n": [1, 2]] as [String: Any]
    let base = try? PropertyListSerialization.data(fromPropertyList: v, format: .binary, options: 0)
    r.record("base_ok", base != nil)
    do {
        let d = try PropertyListSerialization.data(fromPropertyList: v, format: .binary, options: Int.max)
        r.record("threw", false)
        r.record("equal_to_options_0", d == base)
        r.record("length", d.count)
    } catch {
        r.record("threw", true)
        noteError(r, "error_", error)
    }
}
