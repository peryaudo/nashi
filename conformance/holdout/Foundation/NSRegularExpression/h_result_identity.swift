// SPDX-License-Identifier: Apache-2.0
// What a result of a match holds.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_result_identity(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("k+") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "okk", range: full("okk")) else { r.record("found", false); return }
    r.record("expression", m.regularExpression === re)
    r.record("copy_equal", (m.copy() as? NSTextCheckingResult)?.isEqual(m) ?? false)
    r.record("class", type(of: m) == NSTextCheckingResult.self)
}
