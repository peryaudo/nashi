// SPDX-License-Identifier: Apache-2.0
// C1: pattern of a literal expression.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c1_pattern_ignore_metacharacters(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"a.(b)/c"#, .ignoreMetacharacters) else { r.record("created", false); return }
    r.record("pattern", re.pattern)
}
