// SPDX-License-Identifier: Apache-2.0
// F2: hitEnd and requiredEnd.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_f2_end_flags_plus_in_range(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"a+"#) else { r.record("created", false); return }
    let s = "aab"
    var calls: [[String]] = []
    re.enumerateMatches(in: s, options: .reportCompletion, range: NSRange(location: 0, length: 2)) { m, flags, stop in
        calls.append([m.map { rg($0.range) } ?? "nil", String(flags.rawValue)])
    }
    r.record("calls", calls)
}
