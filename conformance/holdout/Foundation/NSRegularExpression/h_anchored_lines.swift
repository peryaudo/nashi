// SPDX-License-Identifier: Apache-2.0
// The anchored option with line anchoring.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_anchored_lines(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    let cases: [(String, String)] = [
        ("^y", "\u{2029}y"),
        ("^y", "\u{85}y"),
        ("^y", "q\u{2029}y"),
        ("[yz]", "\u{85}z"),
        ("yz", "q\r\nyz"),
        ("z", "\rz"),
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
