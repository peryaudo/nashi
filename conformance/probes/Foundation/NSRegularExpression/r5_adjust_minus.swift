// SPDX-License-Identifier: Apache-2.0
// R5: adjustingRanges with an absent range.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r5_adjust_minus(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk("(a)") else { r.record("created", false); return }
    var ranges = [NSRange(location: 2, length: 1), NSRange(location: NSNotFound, length: 0)]
    let m = ranges.withUnsafeMutableBufferPointer {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: 2, regularExpression: re)
    }
    let a = m.adjustingRanges(offset: -1)
    r.record("adjusted", groups(a))
    r.record("original", groups(m))
    r.record("identical", a === m)
    r.record("expression", a.regularExpression === re)
}
