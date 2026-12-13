// SPDX-License-Identifier: Apache-2.0
// M7: the first and the last valid group index.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m7_range_at_index_last(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    guard let re = try? NSRegularExpression(pattern: "x(a)") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "xa", range: NSRange(location: 0, length: 2)) else { r.record("found", false); return }
    r.record("zero", rg(m.range(at: 0)))
    r.record("last", rg(m.range(at: m.numberOfRanges - 1)))
}
