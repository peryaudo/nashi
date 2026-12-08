// SPDX-License-Identifier: Apache-2.0
// S4: writePropertyList to a buffer stream of capacity 20 with a longer XML output: the count, the error, and how many bytes of the buffer changed.
import Foundation
import ProbeKit

/// Writes the value to the stream with an error pointer; records the count returned, whether an error was stored and its record.
private func noteStreamWrite(_ r: Recorder, _ p: String, _ v: Any, _ s: OutputStream, _ f: PropertyListSerialization.PropertyListFormat) -> Int {
    var err: NSError? = nil
    let n = PropertyListSerialization.writePropertyList(v, to: s, format: f, options: 0, error: &err)
    r.record(p + "count", n)
    r.record(p + "error_set", err != nil)
    if let err { noteError(r, p + "error_", err) }
    return n
}

/// What a memory stream holds.
private func written(_ s: OutputStream) -> Data? { s.property(forKey: .dataWrittenToMemoryStreamKey) as? Data }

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

func probe_Foundation_PropertyList_s4_buffer_capacity_20_other(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0xAA, count: 20)
    let changed: Int = buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 20)
        s.open()
        _ = noteStreamWrite(r, "", ["a long enough string"], s, .xml)
        r.record("status", s.streamStatus.rawValue)
        s.close()
        return p.filter { $0 != 0xAA }.count
    }
    r.record("bytes_changed", changed)
    r.record("prefix", String(decoding: buffer.prefix(changed), as: UTF8.self))
}
