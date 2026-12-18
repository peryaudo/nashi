// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_amber_zinnia(_ r: Recorder) {
    let inputs: [UInt32] = [0xC1200000, 0x7F854321]
    r.record("results", inputs.map { String(NSSwapFloat(NSSwappedFloat(v: $0)).v, radix: 16) })
}
