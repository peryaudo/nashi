// SPDX-License-Identifier: Apache-2.0
// M7: a group index out of bounds; may end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m7_range_at_index_too_big(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(a)") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "a", range: full("a")) else { r.record("found", false); return }
    r.record("range", rg(m.range(at: m.numberOfRanges)))
}
