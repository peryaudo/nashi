// SPDX-License-Identifier: Apache-2.0
// T2: digits beyond what twelve groups need.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t2_twelve_groups(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)(k)(l)"#) else { r.record("created", false); return }
    let s = "abcdefghijkl"
    for t in ["$10", "$12", "$1x", "$100", "$13", "$01"] {
        r.record(t, re.stringByReplacingMatches(in: s, range: full(s), withTemplate: t))
    }
}
