// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_yearForWeekOfYear(_ r: Recorder) {
    let path: KeyPath<DateComponents, Int?> = \DateComponents.yearForWeekOfYear
    r.record("writable", (path as PartialKeyPath<DateComponents>) is WritableKeyPath<DateComponents, Int?>)
}
