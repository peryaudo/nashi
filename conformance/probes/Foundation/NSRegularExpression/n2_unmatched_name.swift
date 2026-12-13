// SPDX-License-Identifier: Apache-2.0
// N2: a named group that did not take part.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_n2_unmatched_name(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(?<a>x)|(?<b>y)") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "y", range: full("y")) else { r.record("found", false); return }
    r.record("a", rg(m.range(withName: "a")))
    r.record("b", rg(m.range(withName: "b")))
}
