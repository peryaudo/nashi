// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertHostDoubleToSwapped_nan(_ r: Recorder) {
    let inputs: [UInt64] = [0x7FF8123456789ABC, 0xFFF8123456789ABC, 0x7FF0123456789ABC]
    r.record("results", inputs.map { String(NSConvertHostDoubleToSwapped(Double(bitPattern: $0)).v, radix: 16) })
}
