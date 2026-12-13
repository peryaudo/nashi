// SPDX-License-Identifier: Apache-2.0
// N3: whether the group name compiles.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_n3_group_name_underscore(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(?<a_b>x)") else { r.record("created", false); return }
    r.record("created", true)
    guard let m = re.firstMatch(in: "x", range: full("x")) else { r.record("found", false); return }
    r.record("range", rg(m.range(withName: "a_b")))
}
