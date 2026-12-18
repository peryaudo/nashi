// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapHostLongLongToLittle_pattern(_ r: Recorder) {
    let inputs: [UInt64] = [0x0102030405060708, 0x80FF017F00FE0240]
    r.record("results", inputs.map { String(NSSwapHostLongLongToLittle($0), radix: 16) })
}
