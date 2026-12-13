// SPDX-License-Identifier: Apache-2.0
// F1: the calls of the block and their flags.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_f1_block_both(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"X"#) else { r.record("created", false); return }
    let s = "aXbX"
    var calls: [[String]] = []
    re.enumerateMatches(in: s, options: [.reportCompletion, .reportProgress], range: full(s)) { m, flags, stop in
        calls.append([m.map { rg($0.range) } ?? "nil", String(flags.rawValue)])
    }
    r.record("calls", calls)
}
