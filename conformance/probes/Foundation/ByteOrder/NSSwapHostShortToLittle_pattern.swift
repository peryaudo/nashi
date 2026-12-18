// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapHostShortToLittle_pattern(_ r: Recorder) {
    let inputs: [UInt16] = [0x0102, 0x80FF]
    r.record("results", inputs.map { String(NSSwapHostShortToLittle($0), radix: 16) })
}
