// SPDX-License-Identifier: Apache-2.0
// The convenience methods with no match.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m11_no_match(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("z") else { r.record("created", false); return }
    r.record("count", re.numberOfMatches(in: "abc", range: full("abc")))
    r.record("matches", re.matches(in: "abc", range: full("abc")).count)
    r.record("first_nil", re.firstMatch(in: "abc", range: full("abc")) == nil)
}
