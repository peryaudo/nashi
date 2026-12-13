// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_hash_equal_values_hash_equally(_ r: Recorder) {
    let a = DateComponents(year: 2024, month: 3, day: 10)
    let b = DateComponents(year: 2024, month: 3, day: 10)
    r.record("hashEqual", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
    r.record("differentSetCount", Set([a, DateComponents(year: 2025)]).count)
}
