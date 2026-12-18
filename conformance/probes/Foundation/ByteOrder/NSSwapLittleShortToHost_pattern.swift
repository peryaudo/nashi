// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapLittleShortToHost_pattern(_ r: Recorder) {
    let inputs: [UInt16] = [0x0102, 0x80FF]
    r.record("results", inputs.map { String(NSSwapLittleShortToHost($0), radix: 16) })
}
