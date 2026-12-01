// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l6_init_bytes_valid_utf8(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes: [UInt8] = [0x61, 0xC3, 0xA9]
    r.record("result", onu(NSString(bytes: bytes, length: 3, encoding: NSUTF8StringEncoding)))
}
