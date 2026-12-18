// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedFloat_mutating_copy(_ r: Recorder) {
    var value = NSSwappedFloat(v: 0x01020304)
    let copy = value
    value.v = .max
    r.record("value", String(value.v, radix: 16))
    r.record("copy", String(copy.v, radix: 16))
}
