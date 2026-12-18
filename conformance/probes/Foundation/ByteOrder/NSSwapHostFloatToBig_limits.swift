// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapHostFloatToBig_limits(_ r: Recorder) {
    let inputs: [UInt32] = [Float(-0.0).bitPattern, Float.infinity.bitPattern, Float.greatestFiniteMagnitude.bitPattern, Float.leastNonzeroMagnitude.bitPattern]
    r.record("results", inputs.map { String(NSSwapHostFloatToBig(Float(bitPattern: $0)).v, radix: 16) })
}
