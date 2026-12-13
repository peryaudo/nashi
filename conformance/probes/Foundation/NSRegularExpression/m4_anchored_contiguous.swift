// SPDX-License-Identifier: Apache-2.0
// M4: anchored on matches that follow each other.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m4_anchored_contiguous(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a") else { r.record("created", false); return }
    for s in ["aab", "aba", "baa"] {
        r.record(s, re.matches(in: s, options: .anchored, range: full(s)).map { rg($0.range) })
    }
}
