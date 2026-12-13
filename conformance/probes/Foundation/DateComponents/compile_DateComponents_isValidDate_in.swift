// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_isValidDate_in(_ r: Recorder) {
    let f: (DateComponents) -> (Calendar) -> Bool = DateComponents.isValidDate(in:)
    _ = f
    r.record("compiled", true)
}
