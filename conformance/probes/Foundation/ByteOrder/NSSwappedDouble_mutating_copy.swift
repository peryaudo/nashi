// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedDouble_mutating_copy(_ r: Recorder) {
    var value = NSSwappedDouble(v: 0x0102030405060708)
    let copy = value
    value.v = .max
    r.record("value", String(value.v, radix: 16))
    r.record("copy", String(copy.v, radix: 16))
}
