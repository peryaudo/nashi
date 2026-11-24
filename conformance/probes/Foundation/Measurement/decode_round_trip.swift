// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_decode_round_trip(_ r: Recorder) {
    let original = Measurement(value: 98.6, unit: UnitTemperature.fahrenheit)
    let data = try? JSONEncoder().encode(original)
    let decoded = data.flatMap { try? JSONDecoder().decode(Measurement<UnitTemperature>.self, from: $0) }
    r.record("value", decoded?.value)
    r.record("symbol", decoded?.unit.symbol)
    r.record("equalsOriginal", decoded.map { $0 == original })
}
