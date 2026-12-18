// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_yarrow(_ r: Recorder) {
    let inputs: [UInt64] = [0xC024000000000000]
    r.record("results", inputs.map { String(NSSwapHostDoubleToLittle(Double(bitPattern: $0)).v, radix: 16) })
}
