// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_isLeapMonth(_ r: Recorder) {
    let path: KeyPath<NSDateComponents, Bool> = \NSDateComponents.isLeapMonth
    r.record("writable", (path as PartialKeyPath<NSDateComponents>) is ReferenceWritableKeyPath<NSDateComponents, Bool>)
}
