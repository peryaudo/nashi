// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_date_bySetting(_ r: Recorder) {
    let function: (Calendar) -> (Calendar.Component, Int, Date) -> Date? = Calendar.date(bySetting:value:of:)
    _ = function
    r.record("compiled", true)
}
