// SPDX-License-Identifier: Apache-2.0
// M4: the completion flags after an anchored nonempty match that no candidate follows.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m4_anchored_reporting_after_match(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    guard let re = try? NSRegularExpression(pattern: "a") else { r.record("created", false); return }
    let s = "abb"
    var calls: [[String]] = []
    re.enumerateMatches(in: s, options: [.anchored, .reportCompletion], range: NSRange(location: 0, length: s.utf16.count)) { m, flags, _ in
        calls.append([m.map { rg($0.range) } ?? "nil", String(flags.rawValue)])
    }
    r.record("calls", calls)
}
