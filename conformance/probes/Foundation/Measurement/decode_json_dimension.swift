// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_decode_json_dimension(_ r: Recorder) {
    let json = #"{"value":3,"unit":{"symbol":"km","converter":{"coefficient":1000,"constant":0}}}"#
    let length = try? JSONDecoder().decode(Measurement<UnitLength>.self, from: Data(json.utf8))
    r.record("value", length?.value)
    r.record("symbol", length?.unit.symbol)
    r.record("meters", length?.converted(to: .meters).value)
}
