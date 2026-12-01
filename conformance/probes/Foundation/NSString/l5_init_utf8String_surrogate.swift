// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l5_init_utf8String_surrogate(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func cc(_ b: [UInt8]) -> [CChar] { b.map { CChar(bitPattern: $0) } }
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes = cc([0x61, 0xED, 0xA0, 0x80, 0x62, 0x0])
    r.record("result", onu(NSString(utf8String: bytes)))
}
