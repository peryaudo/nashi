// SPDX-License-Identifier: Apache-2.0
// T5: replacementString for one result.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_t5_replacement_string_offset1(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(b)") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "abc", range: full("abc")) else { r.record("found", false); return }
    r.record("string", re.replacementString(for: m, in: "zabc", offset: 1, template: "[$1]"))
    r.record("range_after", rg(m.range))
}
