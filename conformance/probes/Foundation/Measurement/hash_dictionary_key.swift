// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_hash_dictionary_key(_ r: Recorder) {
    var names: [Measurement<UnitLength>: String] = [:]
    names[Measurement(value: 1, unit: UnitLength.kilometers)] = "first"
    names[Measurement(value: 1000, unit: UnitLength.meters)] = "second"
    r.record("count", names.count)
    r.record("lookup", names[Measurement(value: 100000, unit: UnitLength.centimeters)])
}
