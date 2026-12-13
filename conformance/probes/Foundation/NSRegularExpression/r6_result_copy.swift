// SPDX-License-Identifier: Apache-2.0
// R6: copy() of a result.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r6_result_copy(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk("(a)") else { r.record("created", false); return }
    guard let x = re.firstMatch(in: "a", range: full("a")), let y = re.firstMatch(in: "a", range: full("a")) else { r.record("found", false); return }
    guard let c = x.copy() as? NSTextCheckingResult else { r.record("copied", false); return }
    r.record("identical", c === x)
    r.record("isEqual", c.isEqual(x))
    r.record("ranges", groups(c))
}
