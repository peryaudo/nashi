// SPDX-License-Identifier: Apache-2.0
// Compile probe of MeasurementFormatUnitUsage: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_MeasurementFormatUnitUsage(_ r: Recorder) {
    let type: Any.Type = MeasurementFormatUnitUsage<UnitMass>.self
    _ = type
    r.record("compiled", true)
}
