// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_init_basic(_ r: Recorder) {
    let length = Measurement(value: 5, unit: UnitLength.kilometers)
    r.record("value", length.value)
    r.record("symbol", length.unit.symbol)
}
