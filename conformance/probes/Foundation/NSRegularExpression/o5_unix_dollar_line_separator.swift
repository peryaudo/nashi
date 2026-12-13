// SPDX-License-Identifier: Apache-2.0
// O5: useUnixLineSeparators.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_o5_unix_dollar_line_separator(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    r.record("standard", ms("a$", "a\u{2028}b", .anchorsMatchLines))
    r.record("unix", ms("a$", "a\u{2028}b", [.anchorsMatchLines, .useUnixLineSeparators]))
}
