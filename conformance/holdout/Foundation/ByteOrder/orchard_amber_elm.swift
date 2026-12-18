// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_amber_elm(_ r: Recorder) {
    let inputs: [UInt16] = [0xA419]
    r.record("results", inputs.map { String(NSSwapLittleShortToHost($0), radix: 16) })
}
