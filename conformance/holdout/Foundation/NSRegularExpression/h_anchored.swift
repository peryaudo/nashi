// SPDX-License-Identifier: Apache-2.0
// The anchored option.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_anchored(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("ab") else { r.record("created", false); return }
    for s in ["ababxab", "xab"] {
        r.record(s, re.numberOfMatches(in: s, options: .anchored, range: full(s)))
    }
}
