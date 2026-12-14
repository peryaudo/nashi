// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_frequency_base_symbol(_ r: Recorder) {
    r.record("base_symbol", UnitFrequency.baseUnit().symbol)
}
