// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m6_replaceOccurrences_empty_target(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "abc")
    r.record("length_before", m.length)
    let n = m.replaceOccurrences(of: "", with: "x", options: [], range: NSRange(location: 0, length: 3))
    r.record("count", n)
    r.record("content", units(m))
}
