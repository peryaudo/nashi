// SPDX-License-Identifier: Apache-2.0
// R4: a result of no range; may end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r4_factory_zero_ranges(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(a)") else { r.record("created", false); return }
    var ranges = [NSRange(location: 1, length: 2)]
    let m = ranges.withUnsafeMutableBufferPointer {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: 0, regularExpression: re)
    }
    r.record("count", m.numberOfRanges)
    r.record("range", rg(m.range))
}
