// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapFloat_limits(_ r: Recorder) {
    let inputs: [UInt32] = [0, 1, .max]
    r.record("results", inputs.map { String(NSSwapFloat(NSSwappedFloat(v: $0)).v, radix: 16) })
}
