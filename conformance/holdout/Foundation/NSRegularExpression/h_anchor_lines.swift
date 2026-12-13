// SPDX-License-Identifier: Apache-2.0
// Line anchors.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_anchor_lines(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    let s = "1\r2\n3\u{2029}4"
    r.record("all", ms(#"^\d$"#, s, .anchorsMatchLines))
    r.record("unix", ms(#"^\d$"#, s, [.anchorsMatchLines, .useUnixLineSeparators]))
    r.record("off", ms(#"^\d$"#, s))
}
