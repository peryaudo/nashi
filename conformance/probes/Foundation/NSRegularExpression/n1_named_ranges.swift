// SPDX-License-Identifier: Apache-2.0
// N1: ranges of named groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_n1_named_ranges(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk(#"(?<year>\d{4})-(?<m>\d\d)"#) else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "x2024-05", range: full("x2024-05")) else { r.record("found", false); return }
    r.record("year", rg(m.range(withName: "year")))
    r.record("month", rg(m.range(withName: "m")))
    r.record("numbered", groups(m))
}
