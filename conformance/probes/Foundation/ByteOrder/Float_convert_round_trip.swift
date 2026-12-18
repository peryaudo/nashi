// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_Float_convert_round_trip(_ r: Recorder) {
    let inputs: [UInt32] = [0x3FC00000, Float(-0.0).bitPattern, Float.infinity.bitPattern, Float.greatestFiniteMagnitude.bitPattern, Float.leastNonzeroMagnitude.bitPattern, 0x7FC12345, 0xFFC12345, 0x7F812345]
    r.record("results", inputs.map { String(NSConvertSwappedFloatToHost(NSConvertHostFloatToSwapped(Float(bitPattern: $0))).bitPattern, radix: 16) })
}
