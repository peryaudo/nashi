// SPDX-License-Identifier: Apache-2.0
// N22: an XML input declaring x-mac-cyrillic with string bytes FF: the string read as scalar values, or the error code.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_n22_xmaccyrillic_ff(_ r: Recorder) {
    let bytes: [UInt8] = [0xFF]
    let data = Data("<?xml version=\"1.0\" encoding=\"x-mac-cyrillic\"?>\n<plist version=\"1.0\">\n<string>".utf8) + Data(bytes) + Data("</string>\n</plist>\n".utf8)
    var f = PropertyListSerialization.PropertyListFormat.binary
    do {
        let v = try PropertyListSerialization.propertyList(from: data, options: [], format: &f)
        r.record("threw", false)
        if let s = v as? String {
            r.record("scalars", s.unicodeScalars.map { Int($0.value) })
        } else {
            r.record("not_string", true)
        }
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    }
    r.record("is_xml", f == .xml)
    r.record("is_binary", f == .binary)
}
