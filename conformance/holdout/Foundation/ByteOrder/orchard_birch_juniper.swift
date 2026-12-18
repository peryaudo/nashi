// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_juniper(_ r: Recorder) {
    let inputs: [UInt32] = [0x7F854321]
    r.record("results", inputs.map { String(NSSwapHostFloatToLittle(Float(bitPattern: $0)).v, radix: 16) })
}
