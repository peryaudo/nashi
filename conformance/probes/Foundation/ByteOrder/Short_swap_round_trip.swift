// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_Short_swap_round_trip(_ r: Recorder) {
    let inputs: [UInt16] = [0x0102, 0x80FF, 1, .max]
    r.record("results", inputs.map { String(NSSwapShort(NSSwapShort($0)), radix: 16) })
}
