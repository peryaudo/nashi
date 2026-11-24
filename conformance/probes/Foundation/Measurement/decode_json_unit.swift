// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_decode_json_unit(_ r: Recorder) {
    let json = #"{"value":-2.5,"unit":{"symbol":"widget"}}"#
    let amount = try? JSONDecoder().decode(Measurement<Unit>.self, from: Data(json.utf8))
    r.record("value", amount?.value)
    r.record("symbol", amount?.unit.symbol)
}
