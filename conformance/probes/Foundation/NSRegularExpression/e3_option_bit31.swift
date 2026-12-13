// SPDX-License-Identifier: Apache-2.0
// E3: an option bit no constant names.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e3_option_bit31(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a", NSRegularExpression.Options(rawValue: 1 << 31)) else { r.record("created", false); return }
    r.record("raw", re.options.rawValue)
    r.record("count", re.numberOfMatches(in: "aAa", range: full("aAa")))
}
