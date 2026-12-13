// SPDX-License-Identifier: Apache-2.0
// M4: a start anchor on the attempts after an anchored match.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m4_anchored_line_start(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    guard let re = try? NSRegularExpression(pattern: "^a") else { r.record("created", false); return }
    let s = "aa"
    var calls: [String] = []
    re.enumerateMatches(in: s, options: .anchored, range: NSRange(location: 0, length: s.utf16.count)) { m, _, _ in
        calls.append(m.map { rg($0.range) } ?? "nil")
    }
    r.record("calls", calls)
}
