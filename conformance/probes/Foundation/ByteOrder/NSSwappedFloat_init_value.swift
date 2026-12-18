// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedFloat_init_value(_ r: Recorder) {
    let inputs: [UInt32] = [0, 1, 0x01020304, .max]
    r.record("fields", inputs.map { String(NSSwappedFloat(v: $0).v, radix: 16) })
}
