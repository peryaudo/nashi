// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MyMass: UnitMass, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_base_unit_subclass_mass(_ r: Recorder) {
    let base = MyMass.baseUnit()
    r.record("symbol", base.symbol)
    r.record("isBase", base.isEqual(UnitMass.grams))
}
