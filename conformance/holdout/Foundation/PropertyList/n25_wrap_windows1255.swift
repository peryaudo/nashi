// SPDX-License-Identifier: Apache-2.0
// N25 (N22, N24): an XML input declaring windows-1255, string content a, then the byte, then b, for every byte 0x00 to 0xFF in turn: the scalars read, or the error code.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_n25_wrap_windows1255(_ r: Recorder) {
    let pre: [UInt8] = [0x61]
    let post: [UInt8] = [0x62]
    let head = Data("<?xml version=\"1.0\" encoding=\"windows-1255\"?>\n<plist version=\"1.0\">\n<string>".utf8)
    let tail = Data("</string>\n</plist>\n".utf8)
    for b in 0...255 {
        let data = head + Data(pre) + Data([UInt8(b)]) + Data(post) + tail
        var f = PropertyListSerialization.PropertyListFormat.binary
        let key = String(b + 256, radix: 16).dropFirst()
        do {
            let v = try PropertyListSerialization.propertyList(from: data, options: [], format: &f)
            if let s = v as? String {
                r.record("b_" + key, s.unicodeScalars.map { Int($0.value) })
            } else {
                r.record("b_" + key, "not_string")
            }
        } catch {
            let e = error as NSError
            r.record("b_" + key, [e.domain, String(e.code)])
        }
    }
}
