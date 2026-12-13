// SPDX-License-Identifier: Apache-2.0
// R5: a location moved to exactly zero, with an absent range.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r5_adjust_to_zero(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    guard let re = try? NSRegularExpression(pattern: "(a)") else { r.record("created", false); return }
    var ranges = [NSRange(location: 2, length: 1), NSRange(location: NSNotFound, length: 0)]
    let m = ranges.withUnsafeMutableBufferPointer {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: 2, regularExpression: re)
    }
    let a = m.adjustingRanges(offset: -2)
    r.record("adjusted", (0..<a.numberOfRanges).map { rg(a.range(at: $0)) })
}
