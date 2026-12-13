// SPDX-License-Identifier: Apache-2.0
// O3: two dots over a carriage return and line feed.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_o3_dot_crlf_two_dots(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    r.record("two_dots", ms("a..b", "a\r\nb", .dotMatchesLineSeparators))
    r.record("dot", ms(".", "\r\n", .dotMatchesLineSeparators))
}
