// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapLittleLongToHost_limits(_ r: Recorder) {
    let inputs: [UInt] = [0, 1, .max]
    r.record("results", inputs.map { String(NSSwapLittleLongToHost($0), radix: 16) })
}
