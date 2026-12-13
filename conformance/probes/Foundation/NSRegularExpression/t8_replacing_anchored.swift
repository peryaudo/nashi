// SPDX-License-Identifier: Apache-2.0
// Replacing with a matching option.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t8_replacing_anchored(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a") else { r.record("created", false); return }
    r.record("anchored", re.stringByReplacingMatches(in: "aabaa", options: .anchored, range: full("aabaa"), withTemplate: "-"))
    let m = NSMutableString(string: "aabaa")
    r.record("count", re.replaceMatches(in: m, options: .anchored, range: full("aabaa"), withTemplate: "-"))
    r.record("string", m as String)
}
