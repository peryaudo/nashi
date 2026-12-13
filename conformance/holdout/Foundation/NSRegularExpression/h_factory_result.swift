// SPDX-License-Identifier: Apache-2.0
// A result made of three ranges and then moved.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_factory_result(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk(#"(a)(b)"#) else { r.record("created", false); return }
    var ranges = [NSRange(location: 5, length: 4), NSRange(location: 5, length: 1), NSRange(location: 8, length: 1)]
    let m = ranges.withUnsafeMutableBufferPointer {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: 3, regularExpression: re)
    }
    r.record("ranges", groups(m))
    r.record("moved", groups(m.adjustingRanges(offset: 10)))
    r.record("type", m.resultType.rawValue)
}
