// SPDX-License-Identifier: Apache-2.0
// T1: one template of two groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t1_template_trailing_backslash(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(a)(b)?") else { r.record("created", false); return }
    r.record("result", re.stringByReplacingMatches(in: "xaby a", range: full("xaby a"), withTemplate: #"\"#))
}
