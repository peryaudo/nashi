// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_convert_basic(_ r: Recorder) {
    var length = Measurement(value: 2, unit: UnitLength.kilometers)
    length.convert(to: .meters)
    r.record("value", length.value)
    r.record("symbol", length.unit.symbol)
}
