// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m6_replaceOccurrences(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let all = NSRange(location: 0, length: 5)
    let a = NSMutableString(string: "a-a-a")
    r.record("three", [a.replaceOccurrences(of: "a", with: "b", options: [], range: all)])
    r.record("three_content", units(a))
    let b = NSMutableString(string: "a-a-a")
    r.record("none", [b.replaceOccurrences(of: "x", with: "y", options: [], range: all)])
    r.record("none_content", units(b))
    let c = NSMutableString(string: "a-a-a")
    r.record("two_of_three", [c.replaceOccurrences(of: "a", with: "b", options: [], range: NSRange(location: 1, length: 4))])
    r.record("two_of_three_content", units(c))
    let d = NSMutableString(string: "A-a-A")
    r.record("caseInsensitive", [d.replaceOccurrences(of: "a", with: "b", options: .caseInsensitive, range: all)])
    r.record("caseInsensitive_content", units(d))
    let e = NSMutableString(string: "aaa")
    r.record("backwards_overlap", [e.replaceOccurrences(of: "aa", with: "b", options: .backwards, range: NSRange(location: 0, length: 3))])
    r.record("backwards_overlap_content", units(e))
    let f = NSMutableString(string: "aaab")
    r.record("anchored", [f.replaceOccurrences(of: "a", with: "x", options: .anchored, range: NSRange(location: 0, length: 4))])
    r.record("anchored_content", units(f))
    let g = NSMutableString(string: "a-a-a")
    r.record("longer_with_range", [g.replaceOccurrences(of: "a", with: "xyz", options: [], range: NSRange(location: 2, length: 3))])
    r.record("longer_with_range_content", units(g))
}
