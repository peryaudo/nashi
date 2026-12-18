// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_Double_convert_round_trip(_ r: Recorder) {
    let inputs: [UInt64] = [0x3FF8000000000000, Double(-0.0).bitPattern, Double.infinity.bitPattern, Double.greatestFiniteMagnitude.bitPattern, Double.leastNonzeroMagnitude.bitPattern, 0x7FF8123456789ABC, 0xFFF8123456789ABC, 0x7FF0123456789ABC]
    r.record("results", inputs.map { String(NSConvertSwappedDoubleToHost(NSConvertHostDoubleToSwapped(Double(bitPattern: $0))).bitPattern, radix: 16) })
}
