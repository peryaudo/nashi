// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_orchard_amber_fir(_ r: Recorder) {
    let inputs: [UInt16] = [0xA419]
    r.record("results", inputs.map { String(NSSwapBigShortToHost(NSSwapHostShortToBig($0)), radix: 16) })
}
