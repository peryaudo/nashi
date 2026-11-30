// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x3_anyhashable_int_two(_ r: Recorder) {
    let n = AnyHashable(NSNumber(value: Int(2)))
    r.record("int", n == AnyHashable(Int(2)))
    r.record("double", n == AnyHashable(Double(2.0)))
    r.record("uint8", n == AnyHashable(UInt8(2)))
    r.record("bool", n == AnyHashable(true))
}
