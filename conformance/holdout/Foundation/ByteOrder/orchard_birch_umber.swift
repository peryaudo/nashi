// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_umber(_ r: Recorder) {
    let inputs: [UInt64] = [0x7FF0456789ABCDEF]
    r.record("results", inputs.map { String(NSSwapHostDoubleToBig(Double(bitPattern: $0)).v, radix: 16) })
}
