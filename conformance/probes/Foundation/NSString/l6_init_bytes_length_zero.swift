// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l6_init_bytes_length_zero(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes: [UInt8] = [0x61, 0x62]
    r.record("utf8", opt(NSString(bytes: bytes, length: 0, encoding: NSUTF8StringEncoding)))
    r.record("ascii", opt(NSString(bytes: bytes, length: 0, encoding: NSASCIIStringEncoding)))
}
