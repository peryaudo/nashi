// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_weekOfYear(_ r: Recorder) {
    let path: KeyPath<DateComponents, Int?> = \DateComponents.weekOfYear
    r.record("writable", (path as PartialKeyPath<DateComponents>) is WritableKeyPath<DateComponents, Int?>)
}
