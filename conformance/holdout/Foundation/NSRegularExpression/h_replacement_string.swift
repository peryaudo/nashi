// SPDX-License-Identifier: Apache-2.0
// replacementString for one result.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_replacement_string(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(\d)(\d)"#) else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "ab12", range: full("ab12")) else { r.record("found", false); return }
    r.record("string", re.replacementString(for: m, in: "xxab12", offset: 2, template: "$2$1"))
}
