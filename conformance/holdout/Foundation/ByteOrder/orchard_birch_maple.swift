// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_maple(_ r: Recorder) {
    var value = NSSwappedFloat(v: 0xC1200000)
    let copy = value
    value.v = 0
    r.record("value", String(value.v, radix: 16))
    r.record("copy", String(copy.v, radix: 16))
}
