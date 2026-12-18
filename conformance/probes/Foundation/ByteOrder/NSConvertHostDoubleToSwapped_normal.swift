// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertHostDoubleToSwapped_normal(_ r: Recorder) {
    let inputs: [UInt64] = [0x3FF8000000000000]
    r.record("results", inputs.map { String(NSConvertHostDoubleToSwapped(Double(bitPattern: $0)).v, radix: 16) })
}
