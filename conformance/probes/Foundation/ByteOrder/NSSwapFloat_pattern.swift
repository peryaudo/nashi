// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapFloat_pattern(_ r: Recorder) {
    let inputs: [UInt32] = [0x01020304, 0x3FC00000]
    r.record("results", inputs.map { String(NSSwapFloat(NSSwappedFloat(v: $0)).v, radix: 16) })
}
