// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m6_anchored(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "aaab")
    let n = m.replaceOccurrences(of: "a", with: "x", options: .anchored, range: NSRange(location: 0, length: 4))
    r.record("count", n)
    r.record("units", units(m))
}
