// SPDX-License-Identifier: Apache-2.0
// Normal: isEqual(_:) of two NSData objects made apart with the same three bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_is_equal_same_bytes(_ r: Recorder) {
    let a = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let b = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    withExtendedLifetime((a, b)) {
        r.record("identical", a === b)
        r.record("isEqual", a.isEqual(b))
        r.record("isEqualReversed", b.isEqual(a))
    }
}
