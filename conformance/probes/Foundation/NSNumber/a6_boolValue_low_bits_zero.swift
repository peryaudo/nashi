// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a6_boolValue_low_bits_zero(_ r: Recorder) {
    r.record("int256", NSNumber(value: Int(256)).boolValue)
    r.record("int64TwoPow32", NSNumber(value: Int64(1) << 32).boolValue)
}
