// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a28_replaceOccurrences_anchored_same(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "aab")
    let n = m.replaceOccurrences(of: "a", with: "a", options: .anchored, range: NSMakeRange(0, m.length))
    r.record("count", n)
    r.record("units", units(m))
}
