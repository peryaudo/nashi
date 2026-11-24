// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_isDateInYesterday(_ r: Recorder) {
    let function: (Calendar) -> (Date) -> Bool = Calendar.isDateInYesterday(_:)
    _ = function
    r.record("compiled", true)
}
