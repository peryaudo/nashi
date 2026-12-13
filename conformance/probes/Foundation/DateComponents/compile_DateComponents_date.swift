// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_date(_ r: Recorder) {
    let path: KeyPath<DateComponents, Date?> = \DateComponents.date
    _ = path
    r.record("compiled", true)
}
