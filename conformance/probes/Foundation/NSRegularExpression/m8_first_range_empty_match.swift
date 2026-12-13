// SPDX-License-Identifier: Apache-2.0
// M8: rangeOfFirstMatch, no match against an empty match.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m8_first_range_empty_match(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("x*") else { r.record("created", false); return }
    r.record("range", rg(re.rangeOfFirstMatch(in: "abc", range: full("abc"))))
    r.record("count", re.matches(in: "abc", range: full("abc")).count)
    r.record("first_nil", re.firstMatch(in: "abc", range: full("abc")) == nil)
}
