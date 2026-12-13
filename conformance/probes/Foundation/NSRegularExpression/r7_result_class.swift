// SPDX-License-Identifier: Apache-2.0
// R7: the class of a result.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r7_result_class(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "a", range: full("a")) else { r.record("found", false); return }
    r.record("exact_class", type(of: m) == NSTextCheckingResult.self)
}
