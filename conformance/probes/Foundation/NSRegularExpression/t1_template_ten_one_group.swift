// SPDX-License-Identifier: Apache-2.0
// T1: $10 with one group.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t1_template_ten_one_group(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(a)") else { r.record("created", false); return }
    r.record("result", re.stringByReplacingMatches(in: "xay", range: full("xay"), withTemplate: "<$10>"))
}
