// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l5_init_utf8String_truncated_four(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func cc(_ b: [UInt8]) -> [CChar] { b.map { CChar(bitPattern: $0) } }
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes = cc([0x78, 0xF0, 0x9F, 0x98, 0x0])
    r.record("result", onu(NSString(utf8String: bytes)))
}
