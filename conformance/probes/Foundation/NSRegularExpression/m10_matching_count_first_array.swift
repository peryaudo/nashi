// SPDX-License-Identifier: Apache-2.0
// The convenience methods on several matches.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m10_matching_count_first_array(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk(#"\d+"#) else { r.record("created", false); return }
    let s = "a1b22c333"
    r.record("count", re.numberOfMatches(in: s, range: full(s)))
    r.record("ranges", re.matches(in: s, range: full(s)).map { rg($0.range) })
    r.record("first", groups(re.firstMatch(in: s, range: full(s))))
}
