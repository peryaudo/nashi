// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m6_backwards_overlap(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "aaa")
    let n = m.replaceOccurrences(of: "aa", with: "b", options: .backwards, range: NSRange(location: 0, length: 3))
    r.record("count", n)
    r.record("units", units(m))
}
