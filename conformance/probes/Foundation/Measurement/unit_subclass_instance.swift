// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_subclass_instance(_ r: Recorder) {
    let general = Measurement<Dimension>(value: 1, unit: UnitLength.meters)
    r.record("isLength", general.unit is UnitLength)
    r.record("isMass", general.unit is UnitMass)
    r.record("equalsMeters", general.unit.isEqual(UnitLength.meters))
}
