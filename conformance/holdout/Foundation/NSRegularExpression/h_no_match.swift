// SPDX-License-Identifier: Apache-2.0
// No match.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_no_match(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: "q") else { r.record("created", false); return }
    let g = NSRange(location: 0, length: 4)
    let a = re.rangeOfFirstMatch(in: "wxyz", range: g)
    r.record("not_found", a.location == NSNotFound)
    r.record("length", a.length)
    r.record("first_nil", re.firstMatch(in: "wxyz", range: g) == nil)
    r.record("count", re.matches(in: "wxyz", range: g).count)
}
