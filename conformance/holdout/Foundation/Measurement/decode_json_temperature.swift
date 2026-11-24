// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_decode_json_temperature(_ r: Recorder) {
    let json = #"{"unit":{"converter":{"constant":10,"coefficient":2},"symbol":"deg"},"value":5}"#
    let temperature = try? JSONDecoder().decode(Measurement<UnitTemperature>.self, from: Data(json.utf8))
    r.record("value", temperature?.value)
    r.record("symbol", temperature?.unit.symbol)
    r.record("kelvin", temperature?.converted(to: .kelvin).value)
}
