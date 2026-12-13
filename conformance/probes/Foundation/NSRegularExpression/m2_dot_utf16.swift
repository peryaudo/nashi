// SPDX-License-Identifier: Apache-2.0
// M2: dot over combining marks and surrogate pairs.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m2_dot_utf16(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    r.record("ranges", ms(".", "e\u{301}\u{1F44D}\u{1F3FD}"))
}
