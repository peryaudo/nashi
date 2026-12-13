// SPDX-License-Identifier: Apache-2.0
// C1: pattern reads back.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c1_pattern_plain(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(\d+)\s*x"#) else { r.record("created", false); return }
    r.record("pattern", re.pattern)
    r.record("options", re.options.rawValue)
}
