// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v16_withObjCType_range_other(_ r: Recorder) {
    let living = NSValue(range: NSRange(location: 0, length: 1))
    let range = NSRange(location: 7, length: 3)
    let made = withExtendedLifetime(living) {
        withUnsafeBytes(of: range) { NSValue($0.baseAddress!, withObjCType: living.objCType) }
    }
    r.record("location", made.rangeValue.location)
    r.record("length", made.rangeValue.length)
    r.record("isEqualToRangeValue", made.isEqual(to: NSValue(range: range)))
}
