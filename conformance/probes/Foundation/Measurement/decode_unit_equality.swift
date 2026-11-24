// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_decode_unit_equality(_ r: Recorder) {
    let json = #"{"value":1,"unit":{"symbol":"km","converter":{"coefficient":1000,"constant":0}}}"#
    let length = try? JSONDecoder().decode(Measurement<UnitLength>.self, from: Data(json.utf8))
    r.record("unitEqualsKilometers", length.map { $0.unit.isEqual(UnitLength.kilometers) })
    r.record("equalsKilometer", length.map { $0 == Measurement(value: 1, unit: UnitLength.kilometers) })
}
