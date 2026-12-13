// SPDX-License-Identifier: Apache-2.0
// M3: an empty range at the end of the string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m3_range_empty_at_end(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"a*"#) else { r.record("created", false); return }
    let s = "aaaa"
    let range = NSRange(location: 4, length: 0)
    r.record("count", re.numberOfMatches(in: s, range: range))
    r.record("ranges", re.matches(in: s, range: range).map { rg($0.range) })
    r.record("first", rg(re.rangeOfFirstMatch(in: s, range: range)))
}
