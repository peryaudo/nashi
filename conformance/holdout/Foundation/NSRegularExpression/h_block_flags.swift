// SPDX-License-Identifier: Apache-2.0
// The calls of the block with reportCompletion.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_block_flags(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("ok") else { r.record("created", false); return }
    let s = "ok ok."
    var calls: [[String]] = []
    re.enumerateMatches(in: s, options: .reportCompletion, range: full(s)) { m, flags, _ in
        calls.append([m.map { rg($0.range) } ?? "nil", String(flags.rawValue)])
    }
    r.record("calls", calls)
}
