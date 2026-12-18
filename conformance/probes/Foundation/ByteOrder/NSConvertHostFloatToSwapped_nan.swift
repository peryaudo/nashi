// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertHostFloatToSwapped_nan(_ r: Recorder) {
    let inputs: [UInt32] = [0x7FC12345, 0xFFC12345, 0x7F812345]
    r.record("results", inputs.map { String(NSConvertHostFloatToSwapped(Float(bitPattern: $0)).v, radix: 16) })
}
