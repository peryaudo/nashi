// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a3_narrow_minus_one_to_unsigned(_ r: Recorder) {
    let n = NSNumber(value: Int(-1))
    r.record("uint8Value", String(n.uint8Value))
    r.record("uint16Value", String(n.uint16Value))
    r.record("uint32Value", String(n.uint32Value))
    r.record("uint64Value", String(n.uint64Value))
}
