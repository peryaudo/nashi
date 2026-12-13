// SPDX-License-Identifier: Apache-2.0
// M3: a range outside the string; may end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m3_first_location_not_found(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a") else { r.record("created", false); return }
    r.record("answer", rg(re.rangeOfFirstMatch(in: "aaaa", range: NSRange(location: NSNotFound, length: 0))))
}
