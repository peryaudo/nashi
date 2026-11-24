// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_isDateInTomorrow(_ r: Recorder) {
    let function: (Calendar) -> (Date) -> Bool = Calendar.isDateInTomorrow(_:)
    _ = function
    r.record("compiled", true)
}
