// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_date(_ r: Recorder) {
    let path: KeyPath<NSDateComponents, Date?> = \NSDateComponents.date
    _ = path
    r.record("compiled", true)
}
