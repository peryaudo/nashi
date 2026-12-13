// SPDX-License-Identifier: Apache-2.0
// stringByReplacingMatches in part of the string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t6_replacing_in_range(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a") else { r.record("created", false); return }
    r.record("result", re.stringByReplacingMatches(in: "aaaaaa", range: NSRange(location: 2, length: 2), withTemplate: "-"))
}
