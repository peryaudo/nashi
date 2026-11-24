// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_isDate_inSameDayAs(_ r: Recorder) {
    let function: (Calendar) -> (Date, Date) -> Bool = Calendar.isDate(_:inSameDayAs:)
    _ = function
    r.record("compiled", true)
}
