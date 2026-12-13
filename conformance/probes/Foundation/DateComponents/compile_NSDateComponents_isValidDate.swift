// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_isValidDate(_ r: Recorder) {
    let path: KeyPath<NSDateComponents, Bool> = \NSDateComponents.isValidDate
    _ = path
    r.record("compiled", true)
}
