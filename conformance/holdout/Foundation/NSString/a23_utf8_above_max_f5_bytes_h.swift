// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a23_utf8_above_max_f5_bytes_h(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    let b: [UInt8] = [0xF5, 0x80, 0x80, 0x80]
    r.record("result", onu(NSString(bytes: b, length: b.count, encoding: NSUTF8StringEncoding)))
}
