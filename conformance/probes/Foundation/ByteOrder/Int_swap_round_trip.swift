// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_Int_swap_round_trip(_ r: Recorder) {
    let inputs: [UInt32] = [0x01020304, 0x80FF017F, 1, .max]
    r.record("results", inputs.map { String(NSSwapInt(NSSwapInt($0)), radix: 16) })
}
