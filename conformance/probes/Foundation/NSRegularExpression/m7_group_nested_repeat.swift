// SPDX-License-Identifier: Apache-2.0
// M7: the ranges of nested and repeated groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m7_group_nested_repeat(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func groups(_ m: NSTextCheckingResult?) -> [String] {
        guard let m else { return ["no match"] }
        return (0..<m.numberOfRanges).map { rg(m.range(at: $0)) }
    }
    guard let re = mk(#"((a)|b)+c"#) else { r.record("created", false); return }
    let s = "xabc"
    let m = re.firstMatch(in: s, range: full(s))
    r.record("count", m?.numberOfRanges ?? -1)
    r.record("ranges", groups(m))
}
