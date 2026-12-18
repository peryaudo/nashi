// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_cedar_amber(_ r: Recorder) {
    let inputs: [UInt64] = [0xC024000000000000, UInt64(0xC024000000000000).byteSwapped]
    r.record("results", inputs.map { String(NSSwapLittleDoubleToHost(NSSwappedDouble(v: $0)).bitPattern, radix: 16) })
}
