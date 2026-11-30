// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a6_boolValue_all_bits_set(_ r: Recorder) {
    r.record("intMinusOne", NSNumber(value: Int(-1)).boolValue)
    r.record("uint64Max", NSNumber(value: UInt64.max).boolValue)
}
