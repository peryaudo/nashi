// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p11_range_equality_other(_ r: Recorder) {
    let a = NSValue(range: NSRange(location: 0, length: 0))
    let b = NSValue(range: NSRange(location: 0, length: 0))
    let c = NSValue(range: NSRange(location: 1, length: 0))
    r.record("equalIsEqual", a.isEqual(to: b))
    r.record("equalHashEqual", a.hash == b.hash)
    r.record("otherLocation", a.isEqual(to: c))
}
