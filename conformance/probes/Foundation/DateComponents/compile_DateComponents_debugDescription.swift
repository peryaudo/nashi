// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_debugDescription(_ r: Recorder) {
    let path: KeyPath<DateComponents, String> = \DateComponents.debugDescription
    _ = path
    r.record("compiled", true)
}
