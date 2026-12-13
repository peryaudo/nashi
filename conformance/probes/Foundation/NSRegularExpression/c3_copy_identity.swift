// SPDX-License-Identifier: Apache-2.0
// C3: what copy() answers.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c3_copy_identity(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(a)", .anchorsMatchLines) else { r.record("created", false); return }
    guard let c = re.copy() as? NSRegularExpression else { r.record("copied", false); return }
    r.record("identical", c === re)
    r.record("isEqual", c.isEqual(re))
    r.record("pattern", c.pattern)
    r.record("options", c.options.rawValue)
}
