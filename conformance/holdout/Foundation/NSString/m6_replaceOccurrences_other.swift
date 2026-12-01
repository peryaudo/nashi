// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m6_replaceOccurrences_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let all = NSRange(location: 0, length: 5)
    let a = NSMutableString(string: "b.b.b")
    r.record("three", [a.replaceOccurrences(of: "b", with: "c", options: [], range: all)])
    r.record("three_content", units(a))
    let b = NSMutableString(string: "b.b.b")
    r.record("none", [b.replaceOccurrences(of: "x", with: "y", options: [], range: all)])
    r.record("none_content", units(b))
    let c = NSMutableString(string: "b.b.b")
    r.record("two_of_three", [c.replaceOccurrences(of: "b", with: "c", options: [], range: NSRange(location: 1, length: 4))])
    r.record("two_of_three_content", units(c))
    let d = NSMutableString(string: "B.b.B")
    r.record("caseInsensitive", [d.replaceOccurrences(of: "b", with: "c", options: .caseInsensitive, range: all)])
    r.record("caseInsensitive_content", units(d))
    let e = NSMutableString(string: "zzzzz")
    r.record("backwards_overlap", [e.replaceOccurrences(of: "zz", with: "y", options: .backwards, range: NSRange(location: 0, length: 5))])
    r.record("backwards_overlap_content", units(e))
    let f = NSMutableString(string: "qqqqr")
    r.record("anchored", [f.replaceOccurrences(of: "q", with: "p", options: .anchored, range: NSRange(location: 0, length: 5))])
    r.record("anchored_content", units(f))
    let g = NSMutableString(string: "b.b.b")
    r.record("longer_with_range", [g.replaceOccurrences(of: "b", with: "1234", options: [], range: NSRange(location: 2, length: 3))])
    r.record("longer_with_range_content", units(g))
}
