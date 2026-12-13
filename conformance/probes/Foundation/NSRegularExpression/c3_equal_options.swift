// SPDX-License-Identifier: Apache-2.0
// C3: isEqual and hash, options.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c3_equal_options(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let x = mk("a+b") else { r.record("created", false); return }
    guard let y = mk("a+b", .caseInsensitive) else { r.record("created", false); return }
    r.record("identical", x === y)
    r.record("isEqual", x.isEqual(y))
    r.record("equals", x == y)
    r.record("same_hash", x.hash == y.hash)
}
