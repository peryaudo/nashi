// SPDX-License-Identifier: Apache-2.0
// M5: the bound options on the whole string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m5_bounds_whole_string(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    for (key, pattern) in [("boundary", #"\bb"#), ("lookbehind", "(?<=a)b"), ("anchors", "^ab$")] {
        guard let re = mk(pattern) else { r.record(key, "not created"); continue }
        let both: NSRegularExpression.MatchingOptions = [.withTransparentBounds, .withoutAnchoringBounds]
        r.record(key, [re.numberOfMatches(in: "ab", range: full("ab")), re.numberOfMatches(in: "ab", options: both, range: full("ab"))])
    }
}
