// SPDX-License-Identifier: Apache-2.0
// F3: stop in the first call with reportCompletion.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_f3_stop_with_completion(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"a"#) else { r.record("created", false); return }
    let s = "aaa"
    var calls: [[String]] = []
    re.enumerateMatches(in: s, options: .reportCompletion, range: full(s)) { m, flags, stop in
        calls.append([m.map { rg($0.range) } ?? "nil", String(flags.rawValue)])
        stop.pointee = true
    }
    r.record("calls", calls)
}
