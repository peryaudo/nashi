// SPDX-License-Identifier: Apache-2.0
// O7: an inline flag turning an option off.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_o7_inline_off(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    guard let re = mk("(?-i)a", .caseInsensitive) else { r.record("created", false); return }
    r.record("ranges", ms("(?-i)a", "Aa", .caseInsensitive))
    r.record("options", re.options.rawValue)
}
