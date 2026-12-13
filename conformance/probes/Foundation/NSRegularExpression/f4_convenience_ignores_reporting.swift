// SPDX-License-Identifier: Apache-2.0
// F4: the reporting options outside enumerateMatches.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_f4_convenience_ignores_reporting(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a") else { r.record("created", false); return }
    let s = "banana"
    let o: NSRegularExpression.MatchingOptions = [.reportProgress, .reportCompletion]
    r.record("matches", [re.matches(in: s, range: full(s)).count, re.matches(in: s, options: o, range: full(s)).count])
    r.record("count", [re.numberOfMatches(in: s, range: full(s)), re.numberOfMatches(in: s, options: o, range: full(s))])
    r.record("first", [rg(re.rangeOfFirstMatch(in: s, range: full(s))), rg(re.firstMatch(in: s, options: o, range: full(s))?.range ?? NSRange(location: NSNotFound, length: 0))])
}
