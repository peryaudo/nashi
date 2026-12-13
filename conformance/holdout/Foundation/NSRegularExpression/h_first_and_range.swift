// SPDX-License-Identifier: Apache-2.0
// The first match and its range.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_first_and_range(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"[A-Z]+"#) else { r.record("created", false); return }
    let g = NSRange(location: 0, length: 10)
    let a = re.rangeOfFirstMatch(in: "abCDefGHij", range: g)
    r.record("range", [a.location, a.length])
    r.record("first", re.firstMatch(in: "abCDefGHij", range: g)?.range.location ?? -1)
    r.record("count", re.numberOfMatches(in: "abCDefGHij", range: g))
}
