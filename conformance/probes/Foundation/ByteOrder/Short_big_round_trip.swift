// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_Short_big_round_trip(_ r: Recorder) {
    let inputs: [UInt16] = [0x0102, 0x80FF, 1, .max]
    r.record("results", inputs.map { String(NSSwapBigShortToHost(NSSwapHostShortToBig($0)), radix: 16) })
}
