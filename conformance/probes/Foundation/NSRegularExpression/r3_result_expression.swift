// SPDX-License-Identifier: Apache-2.0
// R3: the expression a result holds.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r3_result_expression(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "a", range: full("a")) else { r.record("found", false); return }
    r.record("identical", m.regularExpression === re)
    r.record("isEqual", m.regularExpression?.isEqual(re) ?? false)
}
