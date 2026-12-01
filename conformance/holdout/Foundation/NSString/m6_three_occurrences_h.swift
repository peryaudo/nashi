// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m6_three_occurrences_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "x.y.z.w")
    let n = m.replaceOccurrences(of: ".", with: "/", options: [], range: NSRange(location: 0, length: 7))
    r.record("count", n)
    r.record("units", units(m))
}
