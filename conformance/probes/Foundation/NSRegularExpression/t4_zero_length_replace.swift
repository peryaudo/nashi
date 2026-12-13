// SPDX-License-Identifier: Apache-2.0
// T4: replacing zero-length matches.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t4_zero_length_replace(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("x*") else { r.record("created", false); return }
    r.record("abc", re.stringByReplacingMatches(in: "abc", range: full("abc"), withTemplate: "-"))
    r.record("axxb", re.stringByReplacingMatches(in: "axxb", range: full("axxb"), withTemplate: "-"))
}
