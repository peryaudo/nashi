// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class Furlong: UnitLength, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_base_unit_subclass(_ r: Recorder) {
    let base = Furlong.baseUnit()
    r.record("symbol", base.symbol)
    r.record("isMeters", base.isEqual(UnitLength.meters))
}
