// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_LongLong_swap_round_trip(_ r: Recorder) {
    let inputs: [UInt64] = [0x0102030405060708, 0x80FF017F00FE0240, 1, .max]
    r.record("results", inputs.map { String(NSSwapLongLong(NSSwapLongLong($0)), radix: 16) })
}
