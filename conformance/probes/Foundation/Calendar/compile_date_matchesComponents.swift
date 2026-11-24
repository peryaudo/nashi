// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_date_matchesComponents(_ r: Recorder) {
    let function: (Calendar) -> (Date, DateComponents) -> Bool = Calendar.date(_:matchesComponents:)
    _ = function
    r.record("compiled", true)
}
