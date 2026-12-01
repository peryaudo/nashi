// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m6_longer_replacement_with_range(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "a-b-c")
    let n = m.replaceOccurrences(of: "-", with: "+++", options: [], range: NSRange(location: 0, length: 5))
    r.record("count", n)
    r.record("units", units(m))
}
