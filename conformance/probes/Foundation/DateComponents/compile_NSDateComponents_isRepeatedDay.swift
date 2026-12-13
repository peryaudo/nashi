// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_isRepeatedDay(_ r: Recorder) {
    let path: KeyPath<NSDateComponents, Bool> = \NSDateComponents.isRepeatedDay
    r.record("writable", (path as PartialKeyPath<NSDateComponents>) is ReferenceWritableKeyPath<NSDateComponents, Bool>)
}
