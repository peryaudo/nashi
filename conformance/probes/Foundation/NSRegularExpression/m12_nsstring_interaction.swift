// SPDX-License-Identifier: Apache-2.0
// Ranges of a match against NSString.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m12_nsstring_interaction(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("é+") else { r.record("created", false); return }
    let s = "caf\u{E9}\u{E9} e\u{301}"
    let ns = s as NSString
    r.record("length", ns.length)
    r.record("substrings", re.matches(in: s, range: full(s)).map { ns.substring(with: $0.range) })
}
