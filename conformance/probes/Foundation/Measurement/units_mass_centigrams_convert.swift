// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_mass_centigrams_convert(_ r: Recorder) {
    let converted = Measurement(value: 1, unit: UnitMass.centigrams).converted(to: .milligrams)
    r.record("bits", String(converted.value.bitPattern, radix: 16))
    r.record("symbol", converted.unit.symbol)
}
