// SPDX-License-Identifier: Apache-2.0
// C2: a literal pattern has no groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c2_capture_count_literal(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk(#"(a)"#, .ignoreMetacharacters) else { r.record("created", false); return }
    r.record("groups", re.numberOfCaptureGroups)
    r.record("first", groups(re.firstMatch(in: "(a)", range: full("(a)"))))
}
