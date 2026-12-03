// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a24_utf16_one_byte_41_h(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    r.record("result", onu(NSString(data: Data([0x41]), encoding: NSUTF16StringEncoding)))
}
