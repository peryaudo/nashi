// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p10_range_raw_from_objCType(_ r: Recorder) {
    let living = NSValue(range: NSRange(location: 0, length: 1))
    let range = NSRange(location: 4, length: 10)
    let made = withExtendedLifetime(living) {
        withUnsafeBytes(of: range) { NSValue(bytes: $0.baseAddress!, objCType: living.objCType) }
    }
    let fromRange = NSValue(range: range)
    r.record("isEqual", made.isEqual(to: fromRange))
    r.record("location", made.rangeValue.location)
    r.record("length", made.rangeValue.length)
}
