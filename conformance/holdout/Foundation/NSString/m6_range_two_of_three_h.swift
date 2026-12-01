// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m6_range_two_of_three_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "p_q_r_s")
    let n = m.replaceOccurrences(of: "_", with: "=", options: [], range: NSRange(location: 2, length: 5))
    r.record("count", n)
    r.record("units", units(m))
}
