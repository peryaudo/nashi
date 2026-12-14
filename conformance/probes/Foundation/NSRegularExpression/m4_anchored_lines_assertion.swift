// SPDX-License-Identifier: Apache-2.0
// M4: anchored under anchorsMatchLines, patterns starting with an assertion, matching only later.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m4_anchored_lines_assertion(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    let cases: [(String, String)] = [
        (#"\bb"#, "\nb"),
        ("(?=b)b", "a\nb"),
        ("(?<=\n)b", "a\nb"),
        ("$", "a\nb"),
        ("$", "\nb"),
    ]
    let unix: NSRegularExpression.Options = [.anchorsMatchLines, .useUnixLineSeparators]
    for (mode, o) in [("lines", NSRegularExpression.Options.anchorsMatchLines), ("unix", unix)] {
        for (p, s) in cases {
            guard let re = try? NSRegularExpression(pattern: p, options: o) else { r.record("created", false); return }
            let n = NSRange(location: 0, length: s.utf16.count)
            r.record("\(mode) \(p.debugDescription) \(s.debugDescription)", re.matches(in: s, options: .anchored, range: n).map { rg($0.range) })
        }
    }
}
