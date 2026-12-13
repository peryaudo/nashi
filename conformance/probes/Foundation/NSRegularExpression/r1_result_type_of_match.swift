// SPDX-License-Identifier: Apache-2.0
// R1: resultType of a match.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r1_result_type_of_match(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "a", range: full("a")) else { r.record("found", false); return }
    r.record("raw", m.resultType.rawValue)
    r.record("is_regular_expression", m.resultType == .regularExpression)
}
