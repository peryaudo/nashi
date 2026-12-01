// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l7_init_data_utf8_bom(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    r.record("utf8", opt(NSString(data: Data([0xEF, 0xBB, 0xBF, 0x68, 0x69]), encoding: NSUTF8StringEncoding)))
}
