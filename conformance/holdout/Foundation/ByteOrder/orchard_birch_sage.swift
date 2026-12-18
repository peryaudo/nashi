// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_birch_sage(_ r: Recorder) {
    let inputs: [UInt64] = [0x7FF0456789ABCDEF, UInt64(0x7FF0456789ABCDEF).byteSwapped]
    r.record("results", inputs.map { String(NSConvertSwappedDoubleToHost(NSSwappedDouble(v: $0)).bitPattern, radix: 16) })
}
