// SPDX-License-Identifier: Apache-2.0
// isEqual, hash and copy.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_equality(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let a = mk("z{3}", .anchorsMatchLines), let b = mk("z{3}", .anchorsMatchLines), let c = mk("z{3}", .dotMatchesLineSeparators) else { r.record("created", false); return }
    r.record("equal", [a == b, a == c, a.hash == b.hash])
    r.record("copy_identical", (a.copy() as AnyObject) === a)
}
