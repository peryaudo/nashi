// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a23_utf8_bom_alone_data(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    let b: [UInt8] = [0xEF, 0xBB, 0xBF]
    r.record("result", onu(NSString(data: Data(b), encoding: NSUTF8StringEncoding)))
}
