// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a2_ascii_data_high_bytes_in_text_h(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    var out: [[String: Any]] = []
    for b: UInt8 in [0x80, 0xA0, 0xBF, 0xFF] {
        out.append(onu(NSString(data: Data([0x61, b, 0x7A]), encoding: NSASCIIStringEncoding)))
    }
    r.record("results", out)
}
