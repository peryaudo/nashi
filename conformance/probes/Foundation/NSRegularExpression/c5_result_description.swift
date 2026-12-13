// SPDX-License-Identifier: Apache-2.0
// C5: description of a result with addresses masked.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c5_result_description(_ r: Recorder) {
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func mask(_ s: String) -> String {
        let c = Array(s)
        var out = ""
        var i = 0
        while i < c.count {
            if c[i] == "0", i + 1 < c.count, c[i + 1] == "x" {
                out += "0xX"
                i += 2
                while i < c.count, c[i].isHexDigit { i += 1 }
            } else {
                out.append(c[i])
                i += 1
            }
        }
        return out
    }
    guard let re = mk("(b)") else { r.record("created", false); return }
    guard let m = re.firstMatch(in: "abc", range: full("abc")) else { r.record("found", false); return }
    r.record("description", mask(m.description))
}
