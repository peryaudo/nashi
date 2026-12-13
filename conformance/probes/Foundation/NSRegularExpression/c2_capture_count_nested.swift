// SPDX-License-Identifier: Apache-2.0
// C2: nested groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c2_capture_count_nested(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"((a)(b(c)))|d"#) else { r.record("created", false); return }
    r.record("groups", re.numberOfCaptureGroups)
}
