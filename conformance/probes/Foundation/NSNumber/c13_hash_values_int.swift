// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c13_hash_values_int(_ r: Recorder) {
    r.record("zero", String(NSNumber(value: Int(0)).hash))
    r.record("one", String(NSNumber(value: Int(1)).hash))
    r.record("two", String(NSNumber(value: Int(2)).hash))
    r.record("fortyTwo", String(NSNumber(value: Int(42)).hash))
    r.record("minusOne", String(NSNumber(value: Int(-1)).hash))
    r.record("max", String(NSNumber(value: Int.max).hash))
}
