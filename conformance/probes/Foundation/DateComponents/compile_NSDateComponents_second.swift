// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_second(_ r: Recorder) {
    let path: KeyPath<NSDateComponents, Int> = \NSDateComponents.second
    r.record("writable", (path as PartialKeyPath<NSDateComponents>) is ReferenceWritableKeyPath<NSDateComponents, Int>)
}
