// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapDouble_limits(_ r: Recorder) {
    let inputs: [UInt64] = [0, 1, .max]
    r.record("results", inputs.map { String(NSSwapDouble(NSSwappedDouble(v: $0)).v, radix: 16) })
}
