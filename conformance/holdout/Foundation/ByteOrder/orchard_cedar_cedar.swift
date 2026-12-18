// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_cedar_cedar(_ r: Recorder) {
    var value = NSSwappedDouble(v: 0xC024000000000000)
    let copy = value
    value.v = 0
    r.record("value", String(value.v, radix: 16))
    r.record("copy", String(copy.v, radix: 16))
}
