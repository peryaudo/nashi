// SPDX-License-Identifier: Apache-2.0
// U29: isEqual between two fresh formatters and with itself.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_equality_fresh_formatters(_ r: Recorder) {
    let a = ByteCountFormatter()
    let b = ByteCountFormatter()
    r.record("self", a.isEqual(a))
    r.record("other", a.isEqual(b))
    r.record("nil", a.isEqual(nil))
}
