// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_larch(_ r: Recorder) {
    let inputs: [UInt32] = [0x7F854321, UInt32(0x7F854321).byteSwapped]
    r.record("results", inputs.map { String(NSSwapLittleFloatToHost(NSSwappedFloat(v: $0)).bitPattern, radix: 16) })
}
