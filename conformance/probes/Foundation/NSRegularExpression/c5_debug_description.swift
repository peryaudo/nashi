// SPDX-License-Identifier: Apache-2.0
// C5: debugDescription with addresses masked.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c5_debug_description(_ r: Recorder) {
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
    guard let re = mk("x{2}", .anchorsMatchLines) else { r.record("created", false); return }
    r.record("description", mask(re.debugDescription))
}
