// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_amber_violet(_ r: Recorder) {
    let inputs: [UInt64] = [0xA41902B6C835E7D0]
    r.record("results", inputs.map { String(NSSwapHostLongLongToLittle($0), radix: 16) })
}
