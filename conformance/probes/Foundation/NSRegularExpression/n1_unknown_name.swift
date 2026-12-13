// SPDX-License-Identifier: Apache-2.0
// N1: a name the pattern lacks.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_n1_unknown_name(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(?<a>x)") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "x", range: full("x")) else { r.record("found", false); return }
    r.record("nope", rg(m.range(withName: "nope")))
}
