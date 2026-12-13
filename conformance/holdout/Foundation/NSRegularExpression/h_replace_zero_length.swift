// SPDX-License-Identifier: Apache-2.0
// Replacing zero-length matches.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_replace_zero_length(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"\b"#) else { r.record("created", false); return }
    r.record("result", re.stringByReplacingMatches(in: "hi yo", range: full("hi yo"), withTemplate: "|"))
}
