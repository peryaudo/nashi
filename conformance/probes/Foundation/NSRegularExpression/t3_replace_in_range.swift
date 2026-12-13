// SPDX-License-Identifier: Apache-2.0
// T3: replaceMatches in part of the string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t3_replace_in_range(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"a"#) else { r.record("created", false); return }
    let m = NSMutableString(string: "aaaaaa")
    r.record("count", re.replaceMatches(in: m, range: NSRange(location: 1, length: 3), withTemplate: #"bb"#))
    r.record("string", m as String)
}
