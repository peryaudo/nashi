// SPDX-License-Identifier: Apache-2.0
// H5: NSDate.hash of the interval 3.9 against truncation, flooring and the bit pattern.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h5_hash_3_9_other(_ r: Recorder) {
    let t: Double = 3.9
    let h = NSDate(timeIntervalSinceReferenceDate: t).hash
    r.record("is_truncation", h == Int(t))
    r.record("is_floor", h == Int(t.rounded(.down)))
    r.record("is_bit_pattern", h == Int(bitPattern: UInt(t.bitPattern)))
}
