// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSConvertSwappedFloatToHost_limits(_ r: Recorder) {
    let inputs: [UInt32] = [Float(-0.0).bitPattern, Float.infinity.bitPattern, Float.greatestFiniteMagnitude.bitPattern, Float.leastNonzeroMagnitude.bitPattern, UInt32(Float(-0.0).bitPattern).byteSwapped, UInt32(Float.infinity.bitPattern).byteSwapped, UInt32(Float.greatestFiniteMagnitude.bitPattern).byteSwapped, UInt32(Float.leastNonzeroMagnitude.bitPattern).byteSwapped]
    r.record("results", inputs.map { String(NSConvertSwappedFloatToHost(NSSwappedFloat(v: $0)).bitPattern, radix: 16) })
}
