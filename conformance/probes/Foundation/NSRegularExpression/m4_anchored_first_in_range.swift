// SPDX-License-Identifier: Apache-2.0
// M4: anchored at the start of the search range.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m4_anchored_first_in_range(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("b") else { r.record("created", false); return }
    r.record("at_start", rg(re.rangeOfFirstMatch(in: "ab", options: .anchored, range: NSRange(location: 1, length: 1))))
    r.record("not_at_start", rg(re.rangeOfFirstMatch(in: "ab", options: .anchored, range: NSRange(location: 0, length: 2))))
}
