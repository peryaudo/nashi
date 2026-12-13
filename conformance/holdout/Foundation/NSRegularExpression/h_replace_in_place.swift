// SPDX-License-Identifier: Apache-2.0
// replaceMatches in place.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_replace_in_place(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"[aeiou]"#) else { r.record("created", false); return }
    let m = NSMutableString(string: "education")
    r.record("count", re.replaceMatches(in: m, range: NSRange(location: 2, length: 5), withTemplate: "($0)"))
    r.record("string", m as String)
}
