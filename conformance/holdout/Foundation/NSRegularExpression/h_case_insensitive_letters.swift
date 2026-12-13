// SPDX-License-Identifier: Apache-2.0
// caseInsensitive beyond ASCII.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_case_insensitive_letters(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    r.record("greek", ms("σ", "ΣσςΣ", .caseInsensitive))
    r.record("accent", ms("é", "É é e", .caseInsensitive))
}
