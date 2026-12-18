// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedDouble_init_value(_ r: Recorder) {
    let inputs: [UInt64] = [0, 1, 0x0102030405060708, .max]
    r.record("fields", inputs.map { String(NSSwappedDouble(v: $0).v, radix: 16) })
}
