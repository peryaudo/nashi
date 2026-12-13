// SPDX-License-Identifier: Apache-2.0
// M5: matching at the bounds of the search range.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m5_transparent_lookbehind(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk(#"(?<=a)b"#) else { r.record("created", false); return }
    let s = "ab"
    let part = NSRange(location: 1, length: 1)
    r.record("part", re.matches(in: s, range: part).map { rg($0.range) })
    r.record("part_option", re.matches(in: s, options: .withTransparentBounds, range: part).map { rg($0.range) })
}
