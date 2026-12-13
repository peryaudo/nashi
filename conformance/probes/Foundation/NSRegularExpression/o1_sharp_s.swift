// SPDX-License-Identifier: Apache-2.0
// O1: sharp s and SS.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_o1_sharp_s(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    r.record("sharp_in_SS", ms(#"ß"#, "SS", .caseInsensitive))
    r.record("SS_in_sharp", ms(#"SS"#, "ß", .caseInsensitive))
}
