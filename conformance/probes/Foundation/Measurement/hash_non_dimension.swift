// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_hash_non_dimension(_ r: Recorder) {
    let first = Unit(symbol: "widget")
    let second = Unit(symbol: "widget")
    let amounts: Set = [Measurement(value: 1, unit: first), Measurement(value: 1, unit: second), Measurement(value: 2, unit: first)]
    r.record("sameHash", Measurement(value: 1, unit: first).hashValue == Measurement(value: 1, unit: second).hashValue)
    r.record("count", amounts.count)
}
