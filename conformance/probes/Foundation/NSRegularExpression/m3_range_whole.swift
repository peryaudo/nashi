// SPDX-License-Identifier: Apache-2.0
// M3: the longest range of the string.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m3_range_whole(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    guard let re = try? NSRegularExpression(pattern: "a") else { r.record("created", false); return }
    let s = "aaaa"
    let range = NSRange(location: 0, length: 4)
    r.record("count", re.numberOfMatches(in: s, range: range))
    r.record("ranges", re.matches(in: s, range: range).map { rg($0.range) })
    r.record("first", rg(re.rangeOfFirstMatch(in: s, range: range)))
}
