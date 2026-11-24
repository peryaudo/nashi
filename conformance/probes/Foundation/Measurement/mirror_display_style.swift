// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_mirror_display_style(_ r: Recorder) {
    let mirror = Mirror(reflecting: Measurement(value: 5, unit: UnitLength.kilometers))
    r.record("isStruct", mirror.displayStyle == .struct)
    r.record("hasStyle", mirror.displayStyle != nil)
    r.record("subjectIsMeasurement", mirror.subjectType == Measurement<UnitLength>.self)
}
