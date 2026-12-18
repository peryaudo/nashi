// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_kelp(_ r: Recorder) {
    let inputs: [UInt32] = [0xC1200000, UInt32(0xC1200000).byteSwapped]
    r.record("results", inputs.map { String(NSSwapLittleFloatToHost(NSSwappedFloat(v: $0)).bitPattern, radix: 16) })
}
