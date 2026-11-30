// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a6_boolValue_low_bits_zero_other(_ r: Recorder) {
    r.record("int512", NSNumber(value: Int(512)).boolValue)
    r.record("int64TwoPow40", NSNumber(value: Int64(1) << 40).boolValue)
}
