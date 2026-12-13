// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_timeZone(_ r: Recorder) {
    let path: KeyPath<NSDateComponents, TimeZone?> = \NSDateComponents.timeZone
    r.record("writable", (path as PartialKeyPath<NSDateComponents>) is ReferenceWritableKeyPath<NSDateComponents, TimeZone?>)
}
