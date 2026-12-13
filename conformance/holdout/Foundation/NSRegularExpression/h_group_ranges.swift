// SPDX-License-Identifier: Apache-2.0
// Ranges of groups that did and did not take part.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_group_ranges(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk(#"(\d+)(?:-(\d+))?(px)?"#) else { r.record("created", false); return }
    r.record("matches", re.matches(in: "3-4 7px", range: full("3-4 7px")).map { groups($0) })
}
