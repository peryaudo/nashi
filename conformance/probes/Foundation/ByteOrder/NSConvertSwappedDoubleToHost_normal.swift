// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertSwappedDoubleToHost_normal(_ r: Recorder) {
    let inputs: [UInt64] = [0x3FF8000000000000, UInt64(0x3FF8000000000000).byteSwapped]
    r.record("results", inputs.map { String(NSConvertSwappedDoubleToHost(NSSwappedDouble(v: $0)).bitPattern, radix: 16) })
}
