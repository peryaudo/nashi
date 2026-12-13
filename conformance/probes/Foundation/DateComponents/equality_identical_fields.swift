// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_equality_identical_fields(_ r: Recorder) {
    let a = DateComponents(year: 2024, month: 3, day: 10)
    let b = DateComponents(year: 2024, month: 3, day: 10)
    r.record("equal", a == b)
    r.record("notEqualOperator", a != b)
    r.record("emptyEqualsEmpty", DateComponents() == DateComponents())
}
