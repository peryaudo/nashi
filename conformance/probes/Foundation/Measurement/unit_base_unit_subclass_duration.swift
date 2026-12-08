// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MyDuration: UnitDuration, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_base_unit_subclass_duration(_ r: Recorder) {
    let base = MyDuration.baseUnit()
    r.record("symbol", base.symbol)
    r.record("isBase", base.isEqual(UnitDuration.seconds))
}
