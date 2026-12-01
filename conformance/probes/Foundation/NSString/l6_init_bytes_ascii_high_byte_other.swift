// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l6_init_bytes_ascii_high_byte_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes: [UInt8] = [0x80, 0x41]
    r.record("ascii", opt(NSString(bytes: bytes, length: 2, encoding: NSASCIIStringEncoding)))
}
