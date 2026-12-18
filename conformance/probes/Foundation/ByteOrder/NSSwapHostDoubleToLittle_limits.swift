// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwapHostDoubleToLittle_limits(_ r: Recorder) {
    let inputs: [UInt64] = [Double(-0.0).bitPattern, Double.infinity.bitPattern, Double.greatestFiniteMagnitude.bitPattern, Double.leastNonzeroMagnitude.bitPattern]
    r.record("results", inputs.map { String(NSSwapHostDoubleToLittle(Double(bitPattern: $0)).v, radix: 16) })
}
