// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l7_init_data_invalid_utf8_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes: [UInt8] = [0xC0, 0x7A]
    r.record("result", onu(NSString(data: Data(bytes), encoding: NSUTF8StringEncoding)))
}
