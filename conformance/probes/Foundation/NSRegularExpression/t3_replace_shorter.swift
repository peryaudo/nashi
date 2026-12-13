// SPDX-License-Identifier: Apache-2.0
// T3: replaceMatches with shorter text.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t3_replace_shorter(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"\d+"#) else { r.record("created", false); return }
    let m = NSMutableString(string: "a100b2000c")
    r.record("count", re.replaceMatches(in: m, range: NSRange(location: 0, length: m.length), withTemplate: #"#"#))
    r.record("string", m as String)
}
