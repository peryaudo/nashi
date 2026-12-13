// SPDX-License-Identifier: Apache-2.0
// R4: a result made of one range.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r4_factory_one_range(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk("(a)") else { r.record("created", false); return }
    var ranges = [NSRange(location: 7, length: 0)]
    let m = ranges.withUnsafeMutableBufferPointer {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: 1, regularExpression: re)
    }
    r.record("ranges", groups(m))
}
