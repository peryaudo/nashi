// SPDX-License-Identifier: Apache-2.0
// M4: anchored ^ under anchorsMatchLines from range starts around a line terminator.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_m4_anchored_lines_range_start(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    let cases: [(String, Int)] = [
        ("a\nb", 1),
        ("a\nb", 2),
        ("a\r\nb", 1),
        ("a\r\nb", 2),
        ("a\r\nb", 3),
    ]
    guard let re = try? NSRegularExpression(pattern: "^b", options: .anchorsMatchLines) else { r.record("created", false); return }
    for (s, at) in cases {
        let n = NSRange(location: at, length: s.utf16.count - at)
        r.record("\(s.debugDescription) \(at)", re.matches(in: s, options: .anchored, range: n).map { rg($0.range) })
    }
}
