// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapHostLongLongToLittle_limits(_ r: Recorder) {
    let inputs: [UInt64] = [0, 1, .max]
    r.record("results", inputs.map { String(NSSwapHostLongLongToLittle($0), radix: 16) })
}
