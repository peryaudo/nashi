// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertSwappedDoubleToHost_limits(_ r: Recorder) {
    let inputs: [UInt64] = [Double(-0.0).bitPattern, Double.infinity.bitPattern, Double.greatestFiniteMagnitude.bitPattern, Double.leastNonzeroMagnitude.bitPattern, UInt64(Double(-0.0).bitPattern).byteSwapped, UInt64(Double.infinity.bitPattern).byteSwapped, UInt64(Double.greatestFiniteMagnitude.bitPattern).byteSwapped, UInt64(Double.leastNonzeroMagnitude.bitPattern).byteSwapped]
    r.record("results", inputs.map { String(NSConvertSwappedDoubleToHost(NSSwappedDouble(v: $0)).bitPattern, radix: 16) })
}
