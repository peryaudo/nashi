// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_one_field_differs(_ r: Recorder) {
    let a = DateComponents(year: 2024, month: 3)
    r.record("monthDiffers", a == DateComponents(year: 2024, month: 4))
    r.record("extraField", a == DateComponents(year: 2024, month: 3, day: 1))
    r.record("zeroVsNil", DateComponents(hour: 0) == DateComponents())
    r.record("nanosecondZeroVsNil", DateComponents(nanosecond: 0) == DateComponents())
}
