// SPDX-License-Identifier: Apache-2.0
// A range inside the string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_search_range(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk(#"\d"#) else { r.record("created", false); return }
    let g = NSRange(location: 2, length: 3)
    r.record("count", re.numberOfMatches(in: "0123456", range: g))
    r.record("ranges", re.matches(in: "0123456", range: g).map { rg($0.range) })
    r.record("first", groups(re.firstMatch(in: "0123456", range: g)))
}
