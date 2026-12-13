// SPDX-License-Identifier: Apache-2.0
// The block calls of an anchored search.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_anchored_reporting(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    guard let re = try? NSRegularExpression(pattern: "x?") else { r.record("created", false); return }
    let s = "xyx"
    var calls: [[String]] = []
    re.enumerateMatches(in: s, options: [.anchored, .reportProgress, .reportCompletion], range: NSRange(location: 0, length: s.utf16.count)) { m, flags, _ in
        calls.append([m.map { rg($0.range) } ?? "nil", String(flags.rawValue)])
    }
    r.record("calls", calls)
}
