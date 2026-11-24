// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_date_from(_ r: Recorder) {
    let function: (Calendar) -> (DateComponents) -> Date? = Calendar.date(from:)
    _ = function
    r.record("compiled", true)
}
