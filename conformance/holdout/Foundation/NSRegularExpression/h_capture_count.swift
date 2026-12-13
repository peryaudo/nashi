// SPDX-License-Identifier: Apache-2.0
// Capturing and other groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_capture_count(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(?:x)(y)(?!z)(?<w>q)(r)?"#) else { r.record("created", false); return }
    r.record("groups", re.numberOfCaptureGroups)
    r.record("pattern", re.pattern)
}
