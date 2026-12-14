// SPDX-License-Identifier: Apache-2.0
// O8: a mixed-case literal pattern under caseInsensitive.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_o8_literal_case_insensitive(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    r.record("ranges", ms("aB.c", "ab.c AB.C aB.c abxc", [.ignoreMetacharacters, .caseInsensitive]))
}
