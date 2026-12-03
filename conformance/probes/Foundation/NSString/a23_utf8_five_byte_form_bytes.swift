// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a23_utf8_five_byte_form_bytes(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    let b: [UInt8] = [0xF8, 0x88, 0x80, 0x80, 0x80]
    r.record("result", onu(NSString(bytes: b, length: b.count, encoding: NSUTF8StringEncoding)))
}
