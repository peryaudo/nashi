// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_amber(_ r: Recorder) {
    let inputs: [UInt32] = [0xC1200000]
    r.record("results", inputs.map { String(NSConvertHostFloatToSwapped(Float(bitPattern: $0)).v, radix: 16) })
}
