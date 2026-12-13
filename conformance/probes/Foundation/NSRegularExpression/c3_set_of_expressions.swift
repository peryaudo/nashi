// SPDX-License-Identifier: Apache-2.0
// C3: expressions as members of a Set.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c3_set_of_expressions(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let a = mk("x"), let b = mk("x"), let c = mk("y") else { r.record("created", false); return }
    r.record("count", Set([a, b, c]).count)
}
