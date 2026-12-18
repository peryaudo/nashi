// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapBigShortToHost_limits(_ r: Recorder) {
    let inputs: [UInt16] = [0, 1, .max]
    r.record("results", inputs.map { String(NSSwapBigShortToHost($0), radix: 16) })
}
