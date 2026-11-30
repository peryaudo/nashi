// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c13_hash_values_int_other(_ r: Recorder) {
    r.record("three", String(NSNumber(value: Int(3)).hash))
    r.record("thousand", String(NSNumber(value: Int(1000)).hash))
    r.record("minusTwo", String(NSNumber(value: Int(-2)).hash))
}
