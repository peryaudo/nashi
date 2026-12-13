// SPDX-License-Identifier: Apache-2.0
// stringByReplacingMatches with no match.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t7_replacing_no_match(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("z") else { r.record("created", false); return }
    r.record("result", re.stringByReplacingMatches(in: "abc", range: full("abc"), withTemplate: "q"))
}
