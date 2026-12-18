// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapLittleIntToHost_pattern(_ r: Recorder) {
    let inputs: [UInt32] = [0x01020304, 0x80FF017F]
    r.record("results", inputs.map { String(NSSwapLittleIntToHost($0), radix: 16) })
}
