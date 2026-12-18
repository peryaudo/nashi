// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapDouble_pattern(_ r: Recorder) {
    let inputs: [UInt64] = [0x0102030405060708, 0x3FF8000000000000]
    r.record("results", inputs.map { String(NSSwapDouble(NSSwappedDouble(v: $0)).v, radix: 16) })
}
