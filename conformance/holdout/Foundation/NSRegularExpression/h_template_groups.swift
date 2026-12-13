// SPDX-License-Identifier: Apache-2.0
// Template references.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_template_groups(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(\w+)@(\w+)"#) else { r.record("created", false); return }
    let s = "a@b c@d"
    for t in ["$2 at $1", "\\$1=$0", "$9|", "$", "${1}"] {
        r.record(t, re.stringByReplacingMatches(in: s, range: full(s), withTemplate: t))
    }
}
