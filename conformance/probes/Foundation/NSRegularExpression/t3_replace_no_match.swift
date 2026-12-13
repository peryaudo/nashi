// SPDX-License-Identifier: Apache-2.0
// T3: replaceMatches with no match.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t3_replace_no_match(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"z"#) else { r.record("created", false); return }
    let m = NSMutableString(string: "abc")
    r.record("count", re.replaceMatches(in: m, range: NSRange(location: 0, length: m.length), withTemplate: #"q"#))
    r.record("string", m as String)
}
