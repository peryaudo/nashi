// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertSwappedFloatToHost_nan(_ r: Recorder) {
    let inputs: [UInt32] = [0x7FC12345, 0xFFC12345, 0x7F812345, UInt32(0x7FC12345).byteSwapped, UInt32(0xFFC12345).byteSwapped, UInt32(0x7F812345).byteSwapped]
    r.record("results", inputs.map { String(NSConvertSwappedFloatToHost(NSSwappedFloat(v: $0)).bitPattern, radix: 16) })
}
