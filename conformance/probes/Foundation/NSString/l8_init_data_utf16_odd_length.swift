// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l8_init_data_utf16_odd_length(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    r.record("utf16", opt(NSString(data: Data([0x00, 0x68, 0x00, 0x69, 0x00]), encoding: NSUTF16StringEncoding)))
}
