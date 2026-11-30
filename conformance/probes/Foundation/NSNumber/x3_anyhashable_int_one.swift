// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x3_anyhashable_int_one(_ r: Recorder) {
    let n = AnyHashable(NSNumber(value: Int(1)))
    r.record("int", n == AnyHashable(Int(1)))
    r.record("int64", n == AnyHashable(Int64(1)))
    r.record("double", n == AnyHashable(Double(1.0)))
    r.record("bool", n == AnyHashable(true))
    r.record("uint8", n == AnyHashable(UInt8(1)))
}
