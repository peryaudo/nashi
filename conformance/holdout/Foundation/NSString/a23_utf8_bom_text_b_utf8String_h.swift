// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a23_utf8_bom_text_b_utf8String_h(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    let b: [UInt8] = [0xEF, 0xBB, 0xBF, 0x62]
    let c: [CChar] = b.map { CChar(bitPattern: $0) } + [0]
    r.record("result", onu(NSString(utf8String: c)))
}
