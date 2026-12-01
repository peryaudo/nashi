// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l9_init_cString_utf8_valid_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func cc(_ b: [UInt8]) -> [CChar] { b.map { CChar(bitPattern: $0) } }
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes = cc([0xE6, 0x97, 0xA5, 0x0])
    r.record("result", onu(NSString(cString: bytes, encoding: NSUTF8StringEncoding)))
}
