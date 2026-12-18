// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_amber_juniper(_ r: Recorder) {
    let inputs: [UInt32] = [0xA41902B6]
    r.record("results", inputs.map { String(NSSwapHostIntToLittle($0), radix: 16) })
}
