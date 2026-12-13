// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_isValidDate(_ r: Recorder) {
    let path: KeyPath<DateComponents, Bool> = \DateComponents.isValidDate
    _ = path
    r.record("compiled", true)
}
