// SPDX-License-Identifier: Apache-2.0
// F5: results read after the enumeration.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_f5_result_kept(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk("(a)(b)?") else { r.record("created", false); return }
    var kept: [NSTextCheckingResult] = []
    re.enumerateMatches(in: "ab a ab", range: full("ab a ab")) { m, _, _ in
        if let m { kept.append(m) }
    }
    r.record("ranges", kept.map { groups($0) })
}
