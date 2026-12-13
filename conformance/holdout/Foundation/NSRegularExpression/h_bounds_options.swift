// SPDX-License-Identifier: Apache-2.0
// The bound options on a part of the string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_bounds_options(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"\bcat\b"#) else { r.record("created", false); return }
    let part = NSRange(location: 1, length: 3)
    r.record("part", rg(re.rangeOfFirstMatch(in: "bcats", range: part)))
    r.record("transparent", rg(re.rangeOfFirstMatch(in: "bcats", options: .withTransparentBounds, range: part)))
    guard let a = mk("^cat$") else { r.record("created", false); return }
    r.record("anchoring", a.numberOfMatches(in: "bcats", range: part))
    r.record("without_anchoring", a.numberOfMatches(in: "bcats", options: .withoutAnchoringBounds, range: part))
}
