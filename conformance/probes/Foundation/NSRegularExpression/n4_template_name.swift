// SPDX-License-Identifier: Apache-2.0
// N4: a group name in a template.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_n4_template_name(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(?<year>\d{4})"#) else { r.record("created", false); return }
    r.record("result", re.stringByReplacingMatches(in: "in 2024.", range: full("in 2024."), withTemplate: "[${year}]"))
    r.record("number_in_braces", re.stringByReplacingMatches(in: "in 2024.", range: full("in 2024."), withTemplate: "[${0}]"))
}
