// SPDX-License-Identifier: Apache-2.0
// R6: two results of one match.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r6_result_equality(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(a)") else { r.record("created", false); return }
    guard let x = re.firstMatch(in: "a", range: full("a")), let y = re.firstMatch(in: "a", range: full("a")) else { r.record("found", false); return }
    r.record("identical", x === y)
    r.record("isEqual", x.isEqual(y))
    r.record("same_hash", x.hash == y.hash)
}
