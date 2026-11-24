// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_startOfDay(_ r: Recorder) {
    let function: (Calendar) -> (Date) -> Date = Calendar.startOfDay(for:)
    _ = function
    r.record("compiled", true)
}
