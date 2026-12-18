// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertSwappedFloatToHost_normal(_ r: Recorder) {
    let inputs: [UInt32] = [0x3FC00000, UInt32(0x3FC00000).byteSwapped]
    r.record("results", inputs.map { String(NSConvertSwappedFloatToHost(NSSwappedFloat(v: $0)).bitPattern, radix: 16) })
}
