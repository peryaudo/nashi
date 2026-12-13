// SPDX-License-Identifier: Apache-2.0
// C2: capturing and other groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c2_capture_count(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(a)(?:b)(?<n>c)(?=d)"#) else { r.record("created", false); return }
    r.record("groups", re.numberOfCaptureGroups)
}
