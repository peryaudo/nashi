// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_isValidDate_in(_ r: Recorder) {
    let f: (NSDateComponents) -> (Calendar) -> Bool = NSDateComponents.isValidDate(in:)
    _ = f
    r.record("compiled", true)
}
