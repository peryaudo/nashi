// SPDX-License-Identifier: Apache-2.0
// M4: anchored ^ under anchorsMatchLines when the range starts with a line terminator.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m4_anchored_lines_leading_terminator(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    let cases: [(String, String)] = [
        ("^b", "\nb"),
        ("^b", "\r\nb"),
        ("^b", "\rb"),
        ("^b", "\u{2028}b"),
        ("^b", "\n\nb"),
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
