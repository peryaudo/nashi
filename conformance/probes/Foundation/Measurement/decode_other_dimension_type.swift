// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_decode_other_dimension_type(_ r: Recorder) {
    let json = #"{"value":1,"unit":{"symbol":"km","converter":{"coefficient":1000,"constant":0}}}"#
    let mass = try? JSONDecoder().decode(Measurement<UnitMass>.self, from: Data(json.utf8))
    r.record("value", mass?.value)
    r.record("symbol", mass?.unit.symbol)
    r.record("kilograms", mass?.converted(to: .kilograms).value)
}
