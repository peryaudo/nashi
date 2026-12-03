// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a24_utf32_mark_le_alone(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    r.record("result", onu(NSString(data: Data([0xFF, 0xFE, 0x00, 0x00]), encoding: NSUTF32StringEncoding)))
}
