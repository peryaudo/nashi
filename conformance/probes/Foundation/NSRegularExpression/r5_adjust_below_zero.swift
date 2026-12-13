// SPDX-License-Identifier: Apache-2.0
// R5: a location moved below zero; may end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r5_adjust_below_zero(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk("(a)") else { r.record("created", false); return }
    var ranges = [NSRange(location: 2, length: 1)]
    let m = ranges.withUnsafeMutableBufferPointer {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: 1, regularExpression: re)
    }
    r.record("adjusted", groups(m.adjustingRanges(offset: -3)))
}
