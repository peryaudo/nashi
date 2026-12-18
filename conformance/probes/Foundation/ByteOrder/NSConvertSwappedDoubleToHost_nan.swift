// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertSwappedDoubleToHost_nan(_ r: Recorder) {
    let inputs: [UInt64] = [0x7FF8123456789ABC, 0xFFF8123456789ABC, 0x7FF0123456789ABC, UInt64(0x7FF8123456789ABC).byteSwapped, UInt64(0xFFF8123456789ABC).byteSwapped, UInt64(0x7FF0123456789ABC).byteSwapped]
    r.record("results", inputs.map { String(NSConvertSwappedDoubleToHost(NSSwappedDouble(v: $0)).bitPattern, radix: 16) })
}
