// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_olive(_ r: Recorder) {
    let inputs: [UInt64] = [0xC024000000000000, 0x7FF0456789ABCDEF]
    r.record("results", inputs.map { String(NSSwapDouble(NSSwappedDouble(v: $0)).v, radix: 16) })
}
